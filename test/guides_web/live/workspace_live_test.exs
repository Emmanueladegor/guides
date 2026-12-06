defmodule GuidesWeb.WorkspaceLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest

  test "anonymous workspace redirects", %{conn: conn} do
    assert conn |> get("/workspace") |> redirected_to() == "/users/log-in"
  end

  describe "authenticated workspace" do
    setup :register_and_log_in_user

    test "signed in learner opens the workspace", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/workspace")
      assert has_element?(view, "#workspace")
      assert has_element?(view, "a[href='/users/settings']")
    end

    test "learning board uses saved scoped data and panel switches preserve drafts", %{
      conn: conn,
      user: user
    } do
      scope = Guides.Accounts.Scope.for_user(user)
      {:ok, path} = Guides.Learning.create_preview(scope)
      {:ok, %{version: version}} = Guides.Learning.get_path(scope, path.id)
      {:ok, _} = Guides.Learning.accept_path(scope, path.id, version.id, 0)
      {:ok, view, _} = live(conn, "/workspace")
      assert has_element?(view, "#learning-board", "0 of 3 steps complete")
      assert has_element?(view, "#learning-board a[href='/roadmap/#{path.id}']")
      view |> element("#show-profile") |> render_click()

      view
      |> form("#profile-form", profile: %{experience: "Draft experience", goal: "Draft goal"})
      |> render_change()

      view |> element("#show-board") |> render_click()
      view |> element("#show-profile") |> render_click()
      assert has_element?(view, "#profile_experience", "Draft experience")
      assert has_element?(view, "#profile-panel", "Unsaved changes")
      assert has_element?(view, "#learning-board", "No confirmed goal yet")
    end

    test "profile deep link opens the editor directly", %{conn: conn} do
      {:ok, view, _} = live(conn, "/workspace?panel=profile")
      assert has_element?(view, "#workspace[data-panel=profile]")
      refute has_element?(view, "#profile-panel[hidden]")
    end

    test "logout ends access", %{conn: conn} do
      logged_out = delete(conn, "/users/log-out")
      assert logged_out |> recycle() |> get("/workspace") |> redirected_to() == "/users/log-in"
    end
  end
end
