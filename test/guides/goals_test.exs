defmodule Guides.GoalsTest do
  use Guides.DataCase, async: true
  import Guides.AccountsFixtures
  alias Guides.{Goals, Profiles, Skills, Learning}

  test "goals and requirements are scoped, versioned and compared with confirmed skills" do
    scope = user_scope_fixture()
    [skill | _] = Skills.search("PostgreSQL")

    {:ok, _} =
      Profiles.confirm(
        scope,
        %{
          "skills" => [
            %{
              "name" => skill["name"],
              "skill_id" => skill["id"],
              "original_text" => "Elixir",
              "level" => "beginner"
            }
          ],
          "experience" => "Practice",
          "goal" => "API"
        },
        0
      )

    assert {:ok, goal} = Goals.save(scope, %{"kind" => "project", "title" => "Build an API"}, 0)

    requirement = %{
      "name" => skill["name"],
      "skill_id" => skill["id"],
      "level" => "intermediate",
      "minutes" => 30,
      "criteria" => "Build and test an endpoint"
    }

    assert {:ok, goal} = Goals.save(scope, %{"requirements" => [requirement]}, goal.version)
    assert [%{status: :develop}] = Goals.gaps(scope, goal)
    assert {:error, :stale} = Goals.save(scope, %{"title" => "Old tab"}, 0)
    assert Goals.get(user_scope_fixture()) == nil
    assert {:ok, path} = Goals.build_path(scope, goal.version)
    assert path.source == "manual"
    assert [%{status: :develop}] = Goals.gaps_for_path(scope, path.id)
    assert Goals.gaps_for_path(user_scope_fixture(), path.id) == []
    assert Goals.gaps_for_path(scope, Ecto.UUID.generate()) == []
    assert {:ok, same} = Goals.build_path(scope, goal.version)
    assert path.id == same.id
    {:ok, %{version: version}} = Learning.get_path(scope, path.id)
    assert Learning.total_minutes(version.steps) == 30
    assert {:ok, _} = Learning.accept_path(scope, path.id, version.id, 0)
    assert {:ok, data} = Learning.open_lesson(scope, path.id, hd(version.steps)["key"])
    assert data.lesson.content["quiz"] == []
    assert data.lesson.content["exercise"] == requirement["criteria"]
    current_goal = Goals.get(scope)
    {:ok, _} = Goals.save(scope, %{"title" => "Another destination"}, current_goal.version)
    assert Goals.gaps_for_path(scope, path.id) == []
  end

  test "unknown proficiency needs confirmation; an empty gap does not create a path" do
    scope = user_scope_fixture()
    {:ok, goal} = Goals.save(scope, %{"kind" => "stack", "title" => "Learn Elixir"}, 0)
    assert {:error, :no_gaps} = Goals.build_path(scope, goal.version)

    assert {:error, _} =
             Goals.save(
               scope,
               %{"requirements" => [%{"name" => "Invented", "skill_id" => -1}]},
               goal.version
             )
  end

  test "profile changes recompute gaps and accepted sample history remains accessible" do
    scope = user_scope_fixture()
    {:ok, sample} = Learning.create_preview(scope)
    {:ok, %{version: v}} = Learning.get_path(scope, sample.id)
    {:ok, _} = Learning.accept_path(scope, sample.id, v.id, 0)

    r = %{
      "name" => "Custom skill",
      "skill_id" => nil,
      "level" => "beginner",
      "minutes" => 10,
      "criteria" => "Explain and demonstrate the concept"
    }

    {:ok, goal} =
      Goals.save(scope, %{"kind" => "role", "title" => "New role", "requirements" => [r]}, 0)

    {:ok, path} = Goals.build_path(scope, goal.version)
    assert Learning.current_path(scope).id == sample.id

    {:ok, profile} =
      Profiles.confirm(
        scope,
        %{
          "skills" => [
            %{
              "name" => "Custom skill",
              "skill_id" => nil,
              "original_text" => "Custom skill",
              "level" => "unknown"
            }
          ],
          "experience" => "",
          "goal" => "New role"
        },
        0
      )

    assert [%{status: :confirm}] = Goals.gaps(scope, goal)
    assert {:error, :stale} = Goals.build_path(scope, goal.version, 0)

    {:ok, _} =
      Profiles.confirm(
        scope,
        %{
          "skills" => [
            %{
              "name" => "Custom skill",
              "skill_id" => nil,
              "original_text" => "Custom skill",
              "level" => "advanced"
            }
          ]
        },
        profile.version
      )

    assert [%{status: :covered}] = Goals.gaps(scope, goal)
    assert {:error, :no_gaps} = Goals.build_path(scope, goal.version)
    assert Goals.gaps(user_scope_fixture(), goal) == []
    {:ok, %{version: v}} = Learning.get_path(scope, path.id)
    assert {:ok, _} = Learning.accept_path(scope, path.id, v.id, 0)
    assert Learning.current_path(scope).id == path.id
    assert {:ok, _} = Learning.progress(scope, sample.id)
  end
end
