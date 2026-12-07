defmodule Guides.AIJourneyTest do
  use Guides.DataCase, async: true
  alias Guides.AI.Validator

  test "inferred foundations stay proposals without an assumed proficiency" do
    skill = %{
      "name" => "JavaScript",
      "original" => "built a React site",
      "skill_id" => nil,
      "level" => "advanced",
      "basis" => "inferred"
    }

    assert {:ok, result} =
             Validator.validate(
               "discover_skills",
               %{"question" => "Supporting skills to review", "skills" => [skill]},
               %{"text" => "I built a React site"}
             )

    assert hd(result["skills"])["level"] == "unknown"
    assert hd(result["skills"])["basis"] == "inferred"
  end

  test "explicit learning goals are not current skills" do
    skills =
      Enum.map([{"JavaScript", "JS"}, {"Elixir", "Elixir"}], fn {name, original} ->
        %{"name" => name, "original" => original, "skill_id" => nil, "level" => "unknown"}
      end)

    assert {:ok, result} =
             Validator.validate(
               "discover_skills",
               %{"question" => "What have you built?", "skills" => skills},
               %{"text" => "I know JS but want to learn Elixir."}
             )

    assert Enum.map(result["skills"], & &1["name"]) == ["JavaScript"]
  end

  test "AI roadmap validates durations and graph identifiers" do
    r = %{
      "name" => "Custom skill",
      "skill_id" => nil,
      "level" => "beginner",
      "minutes" => 30,
      "criteria" => "Build and explain an example",
      "why" => "Needed for your goal",
      "outcome" => "Build an example"
    }

    assert {:ok, _} =
             Validator.validate(
               "plan_path",
               %{"summary" => "A focused start", "requirements" => [r]},
               %{}
             )

    assert {:error, :invalid_output} =
             Validator.validate(
               "plan_path",
               %{"summary" => "A focused start", "requirements" => [%{r | "minutes" => -1}]},
               %{}
             )
  end

  test "lesson rejects an answer that is not among quiz choices" do
    q = %{
      "id" => "q1",
      "question" => "Which?",
      "options" => [%{"id" => "a", "label" => "One"}, %{"id" => "b", "label" => "Two"}],
      "answer" => "a",
      "explanation" => "One is right"
    }

    data = %{
      "explanation" => "Concept",
      "code" => "example",
      "walkthrough" => "How it works",
      "exercise" => "Try it",
      "transfers" => [],
      "session_activity" => %{
        "title" => "Try one function",
        "steps" => [
          %{"minutes" => 5, "instruction" => "Write a function"},
          %{"minutes" => 5, "instruction" => "Save its output"}
        ],
        "done_when" => "Output saved",
        "resume" => "Try another input"
      },
      "quiz" => [q]
    }

    assert {:ok, _} = Validator.validate("lesson", data, %{})

    assert {:error, :invalid_output} =
             Validator.validate("lesson", %{data | "quiz" => [%{q | "answer" => "z"}]}, %{})
  end

  test "reviewed roadmap becomes an unaccepted AI path and lesson generation is scoped and cached" do
    import Guides.AccountsFixtures
    alias Guides.{Journey, Learning, Repo, Accounts.Scope, AI.AgentRequest}
    scope = Scope.for_user(user_fixture())
    other = Scope.for_user(user_fixture())

    data = %{
      "skills" => "JS",
      "experience" => "Built websites",
      "level" => "beginner",
      "kind" => "stack",
      "goal" => "Build an Elixir API",
      "targets" => "Elixir",
      "minutes" => "20",
      "days" => "3"
    }

    {:ok, draft} = Journey.save(scope, data, 6, 0)

    r = %{
      "name" => "Elixir",
      "skill_id" => nil,
      "level" => "beginner",
      "minutes" => 30,
      "criteria" => "Write and explain a function",
      "why" => "Start the API with functions",
      "outcome" => "Define a function"
    }

    request =
      Repo.insert!(%AgentRequest{
        user_id: scope.user.id,
        operation: "plan_path",
        context: Journey.ai_context(data, "plan_path"),
        status: "ready",
        result: %{"summary" => "A start", "requirements" => [r]},
        idempotency_key: Ecto.UUID.generate()
      })

    assert {:error, _} = Journey.apply_ai(other, request.id, 0)
    {:ok, reviewed} = Journey.apply_ai(scope, request.id, draft.version)
    {:ok, %{path: path}} = Journey.plan(scope, reviewed.version)
    assert path.source == "ai"
    refute path.selected
    {:ok, path_data} = Learning.get_path(scope, path.id)
    step = hd(path_data.version.steps)
    assert step["why"] == r["why"]
    assert {:error, :not_accepted} = Learning.open_lesson(scope, path.id, step["key"])
    {:ok, _} = Learning.accept_path(scope, path.id, path_data.version.id, path.revision)
    {:ok, lesson_data} = Learning.open_lesson(scope, path.id, step["key"])

    content = %{
      "explanation" => "Functions return values",
      "code" => "fn x -> x end",
      "walkthrough" => "Returns its input",
      "exercise" => "Double a value",
      "quiz" => [
        %{
          "id" => "q1",
          "question" => "What is returned?",
          "options" => [%{"id" => "a", "label" => "Input"}, %{"id" => "b", "label" => "Nothing"}],
          "answer" => "a",
          "explanation" => "The last expression returns x"
        }
      ]
    }

    lesson_request =
      Repo.insert!(%AgentRequest{
        user_id: scope.user.id,
        operation: "lesson",
        context: Learning.lesson_context(scope, lesson_data),
        status: "ready",
        result: content,
        idempotency_key: Ecto.UUID.generate()
      })

    assert {:error, _} = Learning.apply_ai_lesson(other, lesson_data.lesson.id, lesson_request.id)

    assert {:ok, lesson} =
             Learning.apply_ai_lesson(scope, lesson_data.lesson.id, lesson_request.id)

    assert lesson.content["ai_generated"]
    refute Map.has_key?(hd(lesson.content["quiz"]), "answer")
    assert lesson.quiz_key["q1"]["answer"] == "a"
    assert {:ok, ^lesson} = Learning.apply_ai_lesson(scope, lesson.id, lesson_request.id)

    {:ok, changed} =
      Journey.save(
        scope,
        Map.put(reviewed.data, "goal", "A different goal"),
        6,
        Journey.get(scope).version
      )

    assert {:error, :stale} = Journey.apply_ai(scope, request.id, changed.version)
  end

  test "cached results survive more than fifty later requests" do
    import Guides.AccountsFixtures
    alias Guides.{AI, Repo, Accounts.Scope, AI.AgentRequest}
    scope = Scope.for_user(user_fixture())
    context = %{"text" => "original"}

    old =
      Repo.insert!(%AgentRequest{
        user_id: scope.user.id,
        operation: "discover_skills",
        context: context,
        status: "ready",
        idempotency_key: Ecto.UUID.generate(),
        inserted_at: ~U[2026-01-01 00:00:00Z]
      })

    for n <- 1..51 do
      Repo.insert!(%AgentRequest{
        user_id: scope.user.id,
        operation: "discover_skills",
        context: %{"text" => "later #{n}"},
        status: "ready",
        idempotency_key: Ecto.UUID.generate()
      })
    end

    assert AI.latest(scope, "discover_skills", context).id == old.id
  end

  test "applying changed discovered skills invalidates an earlier AI plan" do
    import Guides.AccountsFixtures
    alias Guides.{Journey, Repo, Accounts.Scope, AI.AgentRequest}
    scope = Scope.for_user(user_fixture())
    {:ok, draft} = Journey.save(scope, %{"skills" => "JS"}, 0, 0)

    draft =
      Repo.update!(
        Ecto.Changeset.change(draft,
          data:
            Map.merge(draft.data, %{
              "_ai_requirements" => [%{"name" => "Old"}],
              "_ai_summary" => "Old plan"
            })
        )
      )

    req =
      Repo.insert!(%AgentRequest{
        user_id: scope.user.id,
        operation: "discover_skills",
        context: Journey.ai_context(draft.data, "discover_skills"),
        status: "ready",
        result: %{"skills" => [%{"name" => "JavaScript"}]},
        idempotency_key: Ecto.UUID.generate()
      })

    assert {:ok, updated} = Journey.apply_ai(scope, req.id, draft.version)
    refute Map.has_key?(updated.data, "_ai_requirements")
    refute Map.has_key?(updated.data, "_ai_summary")
  end
end
