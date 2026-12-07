defmodule Guides.LessonActivityTest do
  use Guides.DataCase, async: true
  alias Guides.{AI.Validator, Learning, StudyPreferences, Accounts.Scope}
  import Guides.AccountsFixtures

  def activity do
    %{
      "title" => "Write a pure function",
      "steps" => [
        %{"minutes" => 5, "instruction" => "Compare the JavaScript and Elixir examples."},
        %{"minutes" => 10, "instruction" => "Write double/1 and try zero and a negative value."},
        %{"minutes" => 5, "instruction" => "Save the function and two outputs."}
      ],
      "done_when" => "A function and two observed outputs are saved.",
      "resume" => "Read your saved outputs, then add a non-number input check."
    }
  end

  def content do
    %{
      "explanation" => "Functions return values",
      "code" => "",
      "walkthrough" => "Compare returns",
      "exercise" => "Build a function",
      "transfers" => [
        %{
          "source_skill" => "JavaScript",
          "carries_over" => "Function inputs and return values are familiar.",
          "new_learning" =>
            "Learn Elixir pattern matching; this is not established by JavaScript experience."
        }
      ],
      "session_activity" => activity(),
      "quiz" => [
        %{
          "id" => "q",
          "question" => "Which returns a value?",
          "options" => [
            %{"id" => "a", "label" => "A function"},
            %{"id" => "b", "label" => "A comment"}
          ],
          "answer" => "a",
          "explanation" => "Function evaluation returns a value."
        }
      ]
    }
  end

  def context do
    %{
      "text" =>
        Jason.encode!(%{skills: [%{name: "JavaScript", level: "unknown"}], session_minutes: 20})
    }
  end

  test "generated activities preserve transfers and enforce the supplied time budget" do
    assert {:ok, result} = Validator.validate("lesson", content(), context())
    assert result["session_activity"] == activity()
    assert result["transfers"] == content()["transfers"]

    too_long =
      put_in(content(), ["session_activity", "steps"], [
        %{"minutes" => 20, "instruction" => "Build it"},
        %{"minutes" => 1, "instruction" => "Save it"}
      ])

    assert {:error, :invalid_output} = Validator.validate("lesson", too_long, context())

    zero =
      put_in(content(), ["session_activity", "steps"], [
        %{"minutes" => 0, "instruction" => "Build it"},
        %{"minutes" => 1, "instruction" => "Save it"}
      ])

    assert {:error, :invalid_output} = Validator.validate("lesson", zero, context())

    invented =
      put_in(content(), ["transfers"], [
        %{"source_skill" => "Rust", "carries_over" => "Ownership", "new_learning" => "Processes"}
      ])

    assert {:error, :invalid_output} = Validator.validate("lesson", invented, context())
    assert {:ok, _} = Validator.validate("lesson", Map.put(content(), "transfers", []), context())

    assert {:error, :invalid_output} =
             Validator.validate("lesson", Map.delete(content(), "session_activity"), context())
  end

  test "lesson context supplies owned preference and defaults to twenty minutes" do
    scope = Scope.for_user(user_fixture())
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: version}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, version.id, 0)
    {:ok, data} = Learning.open_lesson(scope, path.id, "values-and-functions")
    assert Jason.decode!(Learning.lesson_context(scope, data)["text"])["session_minutes"] == 20
    {:ok, _} = StudyPreferences.save(scope, %{session_minutes: 15, days_per_week: 3}, 0)
    assert Jason.decode!(Learning.lesson_context(scope, data)["text"])["session_minutes"] == 15
  end
end
