defmodule Guides.StudyPreferencesTest do
  use Guides.DataCase, async: true
  import Guides.AccountsFixtures
  alias Guides.{Accounts.Scope, StudyPreferences}

  test "preferences are explicit, account scoped and version checked" do
    scope = Scope.for_user(user_fixture())
    other = Scope.for_user(user_fixture())
    assert StudyPreferences.get(scope) == nil

    assert {:ok, saved} =
             StudyPreferences.save(scope, %{session_minutes: 20, days_per_week: 3}, 0)

    assert saved.version == 1
    assert StudyPreferences.get(other) == nil

    assert {:error, :stale} =
             StudyPreferences.save(scope, %{session_minutes: 30, days_per_week: 5}, 0)

    assert StudyPreferences.get(scope).session_minutes == 20

    assert {:ok, updated} =
             StudyPreferences.save(
               scope,
               %{session_minutes: 30, days_per_week: 5, user_id: other.user.id},
               1
             )

    assert updated.user_id == scope.user.id
  end

  test "rejects invalid session lengths and days" do
    scope = Scope.for_user(user_fixture())

    for attrs <- [
          %{session_minutes: 0, days_per_week: 3},
          %{session_minutes: 181, days_per_week: 3},
          %{session_minutes: 20, days_per_week: 8},
          %{session_minutes: 20, days_per_week: 0}
        ] do
      assert {:error, %Ecto.Changeset{}} = StudyPreferences.save(scope, attrs, 0)
    end

    assert StudyPreferences.get(scope) == nil
  end

  test "estimates round up sessions and weeks without inventing a deadline" do
    pace = %{session_minutes: 20, days_per_week: 3}
    assert StudyPreferences.estimate(0, pace) == %{sessions: 0, weeks: 0}
    assert StudyPreferences.estimate(61, pace) == %{sessions: 4, weeks: 2}
    assert StudyPreferences.estimate(60, pace) == %{sessions: 3, weeks: 1}
    assert StudyPreferences.estimate(60, nil) == nil
  end
end
