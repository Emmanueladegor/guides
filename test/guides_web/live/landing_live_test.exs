defmodule GuidesWeb.LandingLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest

  test "visitors explore the product before signing up", %{conn: conn} do
    {:ok, view, _} = live(conn, "/")
    assert has_element?(view, "h1", "Know your next step.")
    assert has_element?(view, "#landing-start[href='/users/register']")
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
    assert has_element?(view, "#landing-start[href='/workspace']")
  end
end
