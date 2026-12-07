defmodule Guides.JourneyTest do
  use Guides.DataCase, async: true
  import Guides.AccountsFixtures
  alias Guides.{Journey, Accounts.Scope}

  test "draft resumes, rejects stale saves and stays account scoped" do
    scope = Scope.for_user(user_fixture())
    other = Scope.for_user(user_fixture())
    {:ok, draft} = Journey.save(scope, %{"skills" => "JS, postgres"}, 1, 0)
    assert Journey.get(scope).data["skills"] == "JS, postgres"
    assert Journey.get(other) == nil
    assert {:error, :stale} = Journey.save(scope, %{"skills" => "lost edit"}, 1, 0)
    assert Journey.get(scope).version == draft.version
  end

  test "offline plan preserves confirmed levels and never accepts automatically" do
    scope = Scope.for_user(user_fixture())

    data = %{
      "skills" => "JS",
      "experience" => "Built two websites",
      "level" => "beginner",
      "kind" => "stack",
      "goal" => "Build an Elixir API",
      "targets" => "Elixir, SQL",
      "minutes" => "20",
      "days" => "3"
    }

    {:ok, draft} = Journey.save(scope, data, 6, 0)
    assert {:ok, %{path: path, draft: planned}} = Journey.plan(scope, draft.version)
    assert path.source == "manual"
    refute path.selected
    assert Guides.Profiles.get(scope).skills |> hd() |> Map.get("name") == "JavaScript"
    assert Guides.StudyPreferences.get(scope).session_minutes == 20
    assert planned.version == draft.version + 1
    assert {:ok, %{path: again}} = Journey.plan(scope, Journey.get(scope).version)
    assert again.id == path.id
  end

  test "invalid pace and blank goals cannot create paths" do
    scope = Scope.for_user(user_fixture())
    {:ok, draft} = Journey.save(scope, %{"goal" => "", "minutes" => "-2"}, 6, 0)
    assert {:error, _} = Journey.plan(scope, draft.version)
    assert Guides.Learning.list_paths(scope) == []
  end

  test "a journey cannot silently overwrite newer study settings" do
    scope = Scope.for_user(user_fixture())

    data = %{
      "skills" => "JS",
      "experience" => "Built sites",
      "level" => "beginner",
      "kind" => "stack",
      "goal" => "Build Elixir API",
      "targets" => "Elixir",
      "minutes" => "20",
      "days" => "3"
    }

    {:ok, draft} = Journey.save(scope, data, 6, 0)
    {:ok, _} = Guides.StudyPreferences.save(scope, %{session_minutes: 45, days_per_week: 5}, 0)
    assert {:error, :profile_changed} = Journey.plan(scope, draft.version)
    assert Guides.StudyPreferences.get(scope).session_minutes == 45
  end

  test "valid UTF-8 answers and twenty maximum-length skills remain saveable" do
    scope = Scope.for_user(user_fixture())
    names = Enum.map_join(1..20, ", ", &(String.duplicate("界", 117) <> "#{&1}"))

    assert {:ok, draft} =
             Journey.save(
               scope,
               %{
                 "skills" => names,
                 "review_skills" => names,
                 "experience" => String.duplicate("界", 2000)
               },
               0,
               0
             )

    assert draft.data["review_skills"] == names
  end
end
