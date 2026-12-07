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
    assert has_element?(view, "#journey-ai", "SQL · unconfirmed")
    assert Guides.Journey.get(scope).stage == 0
    view |> element("button[phx-click=use_ai]") |> render_click()
    assert has_element?(view, "button[phx-value-field=level]")
    assert Guides.Journey.get(scope).data["skills"] == "SQL"
  end
end
