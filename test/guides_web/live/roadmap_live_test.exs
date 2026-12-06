defmodule GuidesWeb.RoadmapLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Guides.{Learning, Accounts.Scope}
  setup :register_and_log_in_user

  test "preview is opt-in, opens as draft, then accepts explicitly", %{conn: conn, user: user} do
    {:ok, view, _} = live(conn, "/roadmap")
    assert has_element?(view, "#preview-path", "Explore sample path")
    assert Learning.current_path(Scope.for_user(user)) == nil
    view |> element("#preview-path") |> render_click()
    path = Learning.current_path(Scope.for_user(user))
    {:ok, roadmap, _} = live(conn, "/roadmap/#{path.id}")
    assert has_element?(roadmap, "#path-source", "Sample path")
    assert has_element?(roadmap, "#path-total", "70")
    assert path.active_version == nil
    roadmap |> element("#accept-path") |> render_click()
    assert Learning.current_path(Scope.for_user(user)).active_version == 1
    assert has_element?(roadmap, "#accepted-path")
  end

  test "foreign roadmap is unavailable", %{conn: conn} do
    {:ok, path} = Learning.create_preview(Guides.AccountsFixtures.user_scope_fixture())
    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")
    assert has_element?(view, "#path-unavailable")
    refute render(view) =~ path.title
  end
end
