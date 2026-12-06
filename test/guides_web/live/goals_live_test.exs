defmodule GuidesWeb.GoalsLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Guides.{Goals, Accounts.Scope}
  setup :register_and_log_in_user

  test "goal selection saves before gap review and exposes icon theme controls", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/goals")
    assert has_element?(view, "button[aria-label='Light mode']")
    assert has_element?(view, "button[aria-label='Dark mode']")
    refute has_element?(view, "select#display-mode")

    view
    |> form("#goal-form", goal: %{kind: "project", title: "Build a small API"})
    |> render_submit()

    assert_redirect(view, "/gaps")
    assert Goals.get(Scope.for_user(user)).title == "Build a small API"
  end

  test "requirements connect gaps to a manual roadmap without accepting it", %{
    conn: conn,
    user: user
  } do
    scope = Scope.for_user(user)
    {:ok, _} = Goals.save(scope, %{"kind" => "stack", "title" => "Learn a custom stack"}, 0)
    {:ok, view, _} = live(conn, "/gaps")
    assert has_element?(view, "#build-gap-path[disabled]")

    view
    |> form("#requirement-form",
      requirement: %{
        name: "Custom framework",
        level: "beginner",
        minutes: "35",
        criteria: "Build and test a small feature"
      }
    )
    |> render_submit()

    assert has_element?(view, "#gap-list", "Missing from profile")
    view |> element("#build-gap-path") |> render_click()
    path_id = Goals.get(scope).path_id
    assert_redirect(view, "/roadmap/#{path_id}")
    {:ok, roadmap, _} = live(conn, "/roadmap/#{path_id}")
    assert has_element?(roadmap, "#path-source", "Manual path")
    assert has_element?(roadmap, "#accept-path", "Accept manual path")
    {:ok, %{path: path}} = Guides.Learning.get_path(scope, path_id)
    assert path.active_version == nil
    {:ok, gaps, _} = live(conn, "/gaps")
    gaps |> element("button[aria-label='Remove requirement Custom framework']") |> render_click()
    assert Goals.get(scope).requirements == []
    assert has_element?(gaps, "#no-requirements")
  end
end
