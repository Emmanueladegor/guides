defmodule GuidesWeb.StudySettingsLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Guides.{Accounts.Scope, StudyPreferences, Learning}
  setup :register_and_log_in_user

  test "save pace, reload, and show estimates without changing a path", %{conn: conn, user: user} do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, before} = Learning.get_path(scope, path.id)
    {:ok, view, _} = live(conn, "/learning-settings")
    assert has_element?(view, "#pace-status", "Not saved yet")

    view
    |> form("#pace-form", pace: %{session_minutes: "20", days_per_week: "3"})
    |> render_submit()

    assert has_element?(view, "#pace-status", "Saved")
    assert StudyPreferences.get(scope).session_minutes == 20
    {:ok, reloaded, _} = live(conn, "/learning-settings")
    assert has_element?(reloaded, "input[name='pace[session_minutes]'][value='20']")
    {:ok, roadmap, _} = live(conn, "/roadmap/#{path.id}")
    assert has_element?(roadmap, "#roadmap-pace", "20 min per session")
    assert {:ok, ^before} = Learning.get_path(scope, path.id)
  end

  test "remaining pace uses unfinished work and preserves completed evidence", %{
    conn: conn,
    user: user
  } do
    scope = Scope.for_user(user)
    {:ok, _} = StudyPreferences.save(scope, %{session_minutes: 20, days_per_week: 3}, 0)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: version}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, version.id, 0)
    step = hd(version.steps)

    {:ok, _} =
      Learning.complete_step(scope, path.id, step["key"], %{
        expected_version: 1,
        client_id: Ecto.UUID.generate()
      })

    {:ok, before} = Learning.progress(scope, path.id)
    {:ok, _} = StudyPreferences.save(scope, %{session_minutes: 30, days_per_week: 2}, 1)
    {:ok, view, _} = live(conn, "/progress")
    estimate = StudyPreferences.estimate(before.remaining_minutes, StudyPreferences.get(scope))
    assert has_element?(view, "#progress-pace", "About #{estimate.sessions} session")
    assert has_element?(view, "#progress-summary", "1 of 3 steps complete")
    assert {:ok, ^before} = Learning.progress(scope, path.id)
  end

  test "invalid and stale saves never claim success", %{conn: conn} do
    {:ok, first, _} = live(conn, "/learning-settings")
    {:ok, stale, _} = live(conn, "/learning-settings")

    first
    |> form("#pace-form", pace: %{session_minutes: "0", days_per_week: "3"})
    |> render_submit()

    assert render(first) =~ "must be greater than or equal to 5"

    first
    |> form("#pace-form", pace: %{session_minutes: "30", days_per_week: "4"})
    |> render_submit()

    stale
    |> form("#pace-form", pace: %{session_minutes: "20", days_per_week: "3"})
    |> render_submit()

    assert render(stale) =~ "changed in another tab"
  end
end
