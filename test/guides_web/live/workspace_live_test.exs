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

    test "logout ends access", %{conn: conn} do
      logged_out = delete(conn, "/users/log-out")
      assert logged_out |> recycle() |> get("/workspace") |> redirected_to() == "/users/log-in"
    end
  end
end
