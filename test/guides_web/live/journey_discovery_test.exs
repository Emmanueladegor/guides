defmodule GuidesWeb.JourneyDiscoveryTest do
  use GuidesWeb.ConnCase, async: false
  import Phoenix.LiveViewTest
  setup :register_and_log_in_user

  setup do
    previous = Application.get_env(:guides, :ai_provider)
    Application.put_env(:guides, :ai_provider, Guides.FakeProvider)
    on_exit(fn -> Application.put_env(:guides, :ai_provider, previous) end)
    :ok
  end

  test "submitting a goal starts AI planning without asking for a curriculum", %{
    conn: conn,
    user: user
  } do
    scope = Guides.Accounts.Scope.for_user(user)

    {:ok, _} =
      Guides.Journey.save(
        scope,
        %{
          "skills" => "React, Supabase",
          "experience" => "Built ecommerce",
          "level" => "intermediate",
          "kind" => "role",
          "targets" => "Elixir, Phoenix",
          "detail" => "goal"
        },
        2,
        0
      )

    {:ok, view, _} = live(conn, "/start")

    view
    |> form("#journey-form", journey: %{goal: "Forward deployed AI engineer"})
    |> render_submit()

    refute has_element?(view, "textarea[name='journey[targets]']")
    assert has_element?(view, "#journey-ai", "Connecting")
    [request] = Guides.AI.list_requests(scope)
    assert request.operation == "plan_path"
    assert request.context["text"] =~ "Forward deployed"
    assert Jason.decode!(request.context["text"])["targets"] == ""

    result = %{
      "summary" => "Build on your web experience",
      "requirements" => [
        %{
          "name" => "LLM integration",
          "skill_id" => nil,
          "level" => "beginner",
          "minutes" => 90,
          "criteria" => "Build a grounded assistant",
          "why" => "Connect AI to your existing application",
          "outcome" => "Ship a working assistant"
        }
      ]
    }

    request |> Ecto.Changeset.change(status: "ready", result: result) |> Guides.Repo.update!()
    send(view.pid, {:agent_request_updated, request.id})
    view |> element("#accept-ai-focus") |> render_click()
    assert Guides.Journey.get(scope).stage == 4
    assert Guides.Journey.get(scope).data["_ai_requirements"] != nil
    view |> element("#journey-back") |> render_click()
    assert has_element?(view, "#saved-ai-focus", "LLM integration")
    assert length(Guides.AI.list_requests(scope)) == 1
  end

  test "failed planning keeps answers and offers a complete no-AI path", %{conn: conn, user: user} do
    scope = Guides.Accounts.Scope.for_user(user)

    data = %{
      "skills" => "JavaScript",
      "experience" => "Built dashboards and use AI tools",
      "level" => "intermediate",
      "kind" => "role",
      "goal" => "Deploy AI services",
      "targets" => "",
      "minutes" => "30",
      "days" => "3"
    }

    {:ok, _} = Guides.Journey.save(scope, data, 3, 0)

    {:ok, request} =
      Guides.AI.request(
        scope,
        "plan_path",
        Guides.Journey.ai_context(data, "plan_path"),
        "failure-test"
      )

    request
    |> Ecto.Changeset.change(status: "failed", error_category: "timeout")
    |> Guides.Repo.update!()

    {:ok, view, _} = live(conn, "/start")
    assert has_element?(view, "#journey-ai", "Your answers are saved")
    assert has_element?(view, "#manual-focus-form")
    view |> form("#manual-focus-form", journey: %{targets: "RAG, OpenAI API"}) |> render_submit()

    for values <- [%{minutes: "30"}, %{days: "3"}] do
      view |> form("#journey-form", journey: values) |> render_submit()
    end

    view |> element("#journey-plan") |> render_click()
    assert has_element?(view, "#journey-recommendation", "manually chosen requirements")
    assert length(Guides.AI.list_requests(scope)) == 1
    assert Guides.Journey.get(scope).data["goal"] == "Deploy AI services"

    assert {:error, {:live_redirect, %{to: target}}} =
             view |> element("#journey-accept") |> render_click()

    assert target =~ "/learn/"
  end

  test "header back arrow returns from pending and failed extraction without extra calls", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/start")
    assert has_element?(view, "#journey-home")
    view |> form("#journey-form", journey: %{skills: "I built a React site"}) |> render_submit()
    assert has_element?(view, "#journey-back .hero-arrow-left")
    scope = Guides.Accounts.Scope.for_user(user)
    [request] = Guides.AI.list_requests(scope)
    view |> element("#journey-back") |> render_click()
    assert has_element?(view, "#journey-form")
    assert Guides.Journey.get(scope).data["skills"] == "I built a React site"

    request
    |> Ecto.Changeset.change(status: "failed", error_category: "invalid_output")
    |> Guides.Repo.update!()

    {:ok, failed, _} = live(conn, "/start")
    assert has_element?(failed, "#journey-back")
    assert has_element?(failed, "#journey-ai", "Your answers are saved")

    assert has_element?(
             failed,
             "button[phx-click=generate_ai]",
             "Help identify my current skills"
           )

    failed |> element("#journey-back") |> render_click()
    assert has_element?(failed, "#journey-form")
    assert length(Guides.AI.list_requests(scope)) == 1
  end

  test "inferred chips are labelled after reload and remain removable", %{conn: conn, user: user} do
    scope = Guides.Accounts.Scope.for_user(user)

    {:ok, _} =
      Guides.Journey.save(
        scope,
        %{
          "detail" => "review",
          "review_skills" => "React, JavaScript",
          "inferred_skills" => "JavaScript"
        },
        0,
        0
      )

    {:ok, view, _} = live(conn, "/start")
    assert has_element?(view, ".skill-chip[data-flip-id=JavaScript]", "Inferred")
    assert has_element?(view, "#journey-back")
    view |> element("button[aria-label='Remove JavaScript']") |> render_click()
    refute has_element?(view, "button[aria-label='Remove JavaScript']")
    assert Guides.AI.list_requests(scope) == []
  end

  test "primary action saves prose, shows real pending status, and waits for reviewed skills", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/start")

    view
    |> form("#journey-form", journey: %{skills: "I use SQL for reports. I want to learn Elixir."})
    |> render_submit()

    scope = Guides.Accounts.Scope.for_user(user)
    [request] = Guides.AI.list_requests(scope)
    assert request.context["text"] =~ "I use SQL"
    assert has_element?(view, "#journey-ai", "Reading your experience")
    assert Guides.Journey.get(scope).stage == 0

    assert :ok =
             Guides.AI.GenerateWorker.perform(%Oban.Job{
               args: %{"request_id" => request.id},
               attempt: 1
             })

    send(view.pid, {:agent_request_updated, request.id})
    assert has_element?(view, "#skill-review", "SQL")
    assert Guides.Journey.get(scope).stage == 0
    view |> element("button[phx-click=use_ai]") |> render_click()
    assert has_element?(view, "button[phx-value-field=level]")
    assert Guides.Journey.get(scope).data["skills"] == "SQL"
  end

  test "CV extraction excludes contact data and review edits never make another AI request", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/start")

    text =
      "QA Engineer qa@example.test +2348012345678\n" <>
        String.duplicate("Built SQL reporting dashboards. ", 100)

    render_hook(view, "import_cv", %{"text" => text})
    scope = Guides.Accounts.Scope.for_user(user)
    [request] = Guides.AI.list_requests(scope)
    refute request.context["text"] =~ "qa@example.test"
    refute request.context["text"] =~ "+2348012345678"
    assert String.length(request.context["text"]) > 2000
    assert Guides.Journey.get(scope).data["skills"] == ""

    :ok =
      Guides.AI.GenerateWorker.perform(%Oban.Job{args: %{"request_id" => request.id}, attempt: 1})

    send(view.pid, {:agent_request_updated, request.id})
    assert has_element?(view, "#skill-review")
    view |> element("button[aria-label='Remove SQL']") |> render_click()
    refute has_element?(view, "button[aria-label='Remove SQL']")
    view |> form("#add-skill", %{"skill" => "Power Automate"}) |> render_submit()
    assert has_element?(view, "button[aria-label='Remove Power Automate']")
    assert length(Guides.AI.list_requests(scope)) == 1
    {:ok, restored, _} = live(conn, "/start")
    assert has_element?(restored, "button[aria-label='Remove Power Automate']")
    restored |> element("#confirm-skills") |> render_click()
    assert Guides.Journey.get(scope).data["skills"] == "Power Automate"
    assert Guides.Journey.get(scope).stage == 1
    assert length(Guides.AI.list_requests(scope)) == 1
  end

  test "CV text beyond sixteen kilobytes retains the final skills section", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/start")
    text = String.duplicate("Delivered reporting dashboards. ", 700) <> " Final skills: SQL"
    render_hook(view, "import_cv", %{"text" => text})
    [request] = Guides.AI.list_requests(Guides.Accounts.Scope.for_user(user))
    assert request.context["text"] == text
  end

  test "back returns to confirmed editable chips without another AI call", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/start")
    view |> form("#journey-form", journey: %{skills: "SQL, Python"}) |> render_change()
    view |> element("button[phx-click=review_manual]") |> render_click()
    view |> element("#confirm-skills") |> render_click()
    view |> element("#journey-back") |> render_click()
    assert has_element?(view, "#skill-review")
    assert has_element?(view, "button[aria-label='Remove Python']")
    assert Guides.AI.list_requests(Guides.Accounts.Scope.for_user(user)) == []
  end

  test "late roadmap output cannot replace or crash skill discovery", %{conn: conn, user: user} do
    scope = Guides.Accounts.Scope.for_user(user)
    {:ok, _} = Guides.Journey.save(scope, %{"skills" => "SQL", "goal" => "Build an API"}, 3, 0)
    {:ok, view, _} = live(conn, "/start")
    render_click(view, "generate_ai", %{"operation" => "plan_path"})
    [request] = Guides.AI.list_requests(scope)
    for _ <- 1..3, do: render_click(view, "back")

    request
    |> Ecto.Changeset.change(
      status: "ready",
      result: %{"summary" => "Plan", "requirements" => []}
    )
    |> Guides.Repo.update!()

    send(view.pid, {:agent_request_updated, request.id})
    assert has_element?(view, "#journey-form")
    refute has_element?(view, "#skill-review")
  end
end
