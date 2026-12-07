defmodule GuidesWeb.LandingLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest

  test "visitors explore the product before signing up", %{conn: conn} do
    {:ok, view, _} = live(conn, "/")
    assert has_element?(view, "h1", "Know your next step.")
    assert has_element?(view, "#landing-start[href='/start']")
    assert has_element?(view, "#product-tour", "Illustrative product tour")
    view |> element("#tour-classroom") |> render_click()
    assert has_element?(view, "#tour-panel", "Pattern matching")
    refute has_element?(view, "[data-app-motion]")
    refute has_element?(view, "[data-display-mode=system]")
  end

  test "returning users receive a welcome and workspace route", %{conn: conn} do
    %{conn: conn} = register_and_log_in_user(%{conn: conn})
    {:ok, view, _} = live(conn, "/")
    assert has_element?(view, "#returning-welcome", "Welcome back")
    assert has_element?(view, "#landing-start", "Build my learning path")
    refute has_element?(view, "#account-continue")
    assert has_element?(view, "#landing-start[href='/start']")
  end

  test "only an accepted owned path exposes resume in the account menu", %{conn: conn} do
    %{conn: conn, user: user} = register_and_log_in_user(%{conn: conn})
    scope = Guides.Accounts.Scope.for_user(user)
    {:ok, path} = Guides.Learning.create_preview(scope)
    {:ok, view, _} = live(conn, "/")
    refute has_element?(view, "#account-continue")
    {:ok, data} = Guides.Learning.get_path(scope, path.id)
    {:ok, _} = Guides.Learning.accept_path(scope, path.id, data.version.id, 0)
    {:ok, view, _} = live(conn, "/")
    assert has_element?(view, "#landing-start[href='/start']", "Build my learning path")

    assert has_element?(
             view,
             ".account-menu #account-continue[href='/continue']",
             "Continue my learning"
           )

    {:ok, visitor, _} = live(build_conn(), "/")
    refute has_element?(visitor, "#account-continue")
  end
end
