defmodule GuidesWeb.ProgressLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Guides.{Learning, Accounts.Scope}
  setup :register_and_log_in_user

  test "completion is explicit and progress survives reload", %{conn: conn, user: user} do
    s = Scope.for_user(user)
    {:ok, p} = Learning.create_preview(s)
    {:ok, %{version: v}} = Learning.get_path(s, p.id)
    {:ok, _} = Learning.accept_path(s, p.id, v.id, 0)
    {:ok, classroom, _} = live(conn, "/learn/#{p.id}/values-and-functions")
    classroom |> element("#complete-step") |> render_click()
    assert has_element?(classroom, "#completion-status", "Self-reported completion saved")
    {:ok, progress, _} = live(conn, "/progress")
    assert has_element?(progress, "#progress-summary", "1 of 3")
    assert has_element?(progress, "#progress-summary", "50")
    assert has_element?(progress, "#next-session", "Let the shape guide the code")
    assert has_element?(progress, "#progress-report textarea[readonly]", "1 of 3")
    assert has_element?(progress, "#progress-route", "Done")
    assert has_element?(progress, "#progress-history", "Think in values and functions")
    assert has_element?(progress, "#next-step", "Let the shape guide the code")
  end

  test "no accepted path has a clear empty state", %{conn: conn} do
    {:ok, view, _} = live(conn, "/progress")
    assert has_element?(view, "#progress-empty")
  end
end
