defmodule Guides.DemoReadinessTest do
  use Guides.DataCase, async: true
  import Guides.AccountsFixtures
  alias Guides.{Learning, StudyPreferences}

  test "session plan respects pace without promising completion" do
    step = %{"minutes" => 75}

    assert StudyPreferences.session_plan(step, %{session_minutes: 30}) == %{
             minutes: 30,
             sessions: 3
           }

    assert StudyPreferences.session_plan(step, nil) == nil
    assert StudyPreferences.session_plan(nil, %{session_minutes: 30}) == nil
  end

  test "progress report is scoped, reflects completion and excludes raw saved work" do
    scope = user_scope_fixture()
    {:ok, path} = Learning.create_preview(scope)
    {:ok, data} = Learning.get_path(scope, path.id)
    assert {:error, _} = Learning.progress_report(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, data.version.id, 0)

    {:ok, _} =
      Learning.complete_step(scope, path.id, "values-and-functions", %{
        client_id: "report-test",
        expected_version: 1
      })

    {:ok, lesson_data} = Learning.open_lesson(scope, path.id, "values-and-functions")

    {:ok, _} =
      Learning.submit_evidence(
        scope,
        lesson_data.lesson.id,
        "Private answer content",
        "private-evidence"
      )

    {:ok, report} = Learning.progress_report(scope, path.id)
    assert report =~ "1 of 3"
    assert report =~ "Self-reported"
    assert report =~ "Next: Let the shape guide the code"
    assert report =~ "50 minutes"
    refute report =~ scope.user.email
    refute report =~ "Private answer content"
    assert report =~ "Saved exercises: 1"
    assert {:error, _} = Learning.progress_report(user_scope_fixture(), path.id)
  end
end
