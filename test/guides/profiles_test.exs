defmodule Guides.ProfilesTest do
  use Guides.DataCase, async: true
  alias Guides.{Profiles, Accounts.Scope}
  import Guides.AccountsFixtures

  test "confirmed skills preserve wording and never infer proficiency" do
    scope = Scope.for_user(user_fixture())

    attrs = %{
      "skills" => [%{"name" => "PostgreSQL", "original_text" => "Postgres", "level" => "unknown"}],
      "experience" => "Built one project",
      "goal" => "Build an API"
    }

    assert {:ok, profile} = Profiles.confirm(scope, attrs, 0)
    assert hd(profile.skills)["original_text"] == "Postgres"
    assert hd(profile.skills)["level"] == "unknown"
    assert Profiles.get(scope).goal == "Build an API"
    assert Profiles.get(Scope.for_user(user_fixture())) == nil
  end

  test "stale profile edits cannot overwrite newer work" do
    scope = Scope.for_user(user_fixture())
    attrs = %{"skills" => [], "experience" => "Just starting", "goal" => "Learn Elixir"}
    assert {:ok, _} = Profiles.confirm(scope, attrs, 0)
    assert {:error, :stale} = Profiles.confirm(scope, Map.put(attrs, "goal", "Old goal"), 0)
    assert Profiles.get(scope).goal == "Learn Elixir"
  end

  test "invalid proficiency and taxonomy identity are rejected" do
    scope = Scope.for_user(user_fixture())

    assert {:error, _} =
             Profiles.confirm(
               scope,
               %{"skills" => [%{"name" => "SQL", "level" => "expert", "original_text" => "SQL"}]},
               0
             )

    assert {:error, _} =
             Profiles.confirm(
               scope,
               %{
                 "skills" => [
                   %{
                     "name" => "SQL",
                     "level" => "unknown",
                     "original_text" => "SQL",
                     "skill_id" => "invented-id"
                   }
                 ]
               },
               0
             )
  end
end
