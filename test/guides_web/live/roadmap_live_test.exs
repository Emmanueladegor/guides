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

  test "accepting a revision resumes the first unfinished step", %{conn: conn, user: user} do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: v}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, v.id, 0)

    {:ok, _} =
      Learning.complete_step(scope, path.id, "values-and-functions", %{
        client_id: "first",
        expected_version: 1
      })

    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")
    view |> element("#shorter-path") |> render_click()
    assert has_element?(view, "#revision-preview", "removes 1")
    view |> element("#accept-path") |> render_click()

    assert has_element?(
             view,
             "a[href='/learn/#{path.id}/pattern-matching']",
             "Continue to classroom"
           )
  end

  test "resume preserves an unfinished lesson opened out of order", %{conn: conn, user: user} do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: v}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, v.id, 0)
    {:ok, _} = Learning.open_lesson(scope, path.id, "pattern-matching")
    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")

    assert has_element?(
             view,
             "a[href='/learn/#{path.id}/pattern-matching']",
             "Continue to classroom"
           )
  end
end
