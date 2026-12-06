defmodule GuidesWeb.JourneyLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  setup :register_and_log_in_user

  test "step answers survive closing and reload; acceptance opens a classroom", %{conn: conn} do
    {:ok, view, _} = live(conn, "/start")

    for values <- [
          %{skills: "JS, SQL"},
          %{level: "beginner", experience: "Built a small site"},
          %{kind: "stack", goal: "Build an Elixir API"},
          %{targets: "Elixir, Phoenix"},
          %{minutes: "20"},
          %{days: "3"}
        ] do
      view |> form("#journey-form", journey: values) |> render_submit()
    end

    assert has_element?(view, "#journey-review", "JavaScript")
    view |> element("button[phx-click=close]") |> render_click()
    assert has_element?(view, "#journey-resume")
    {:ok, resumed, _} = live(conn, "/start")
    assert has_element?(resumed, "#journey-review", "Build an Elixir API")
    resumed |> element("#journey-plan") |> render_click()
    assert has_element?(resumed, "#journey-recommendation", "manually chosen requirements")

    assert {:error, {:live_redirect, %{to: target}}} =
             resumed |> element("#journey-accept") |> render_click()

    assert target =~ "/learn/"
    {:ok, lesson, _} = live(conn, target)
    assert has_element?(lesson, "h1", "Elixir")
  end

  test "blank skills cannot advance", %{conn: conn} do
    {:ok, view, _} = live(conn, "/start")
    view |> form("#journey-form", journey: %{skills: " "}) |> render_submit()
    assert has_element?(view, "[role=alert]", "Add a few skills")
  end

  test "fresh accounts enter setup rather than a lesson", %{conn: conn} do
    assert {:error, {:live_redirect, %{to: "/start"}}} = live(conn, "/continue")
    {:ok, view, _} = live(conn, "/start")
    assert has_element?(view, "#journey_skills")
    refute has_element?(view, "#journey-recommendation")
  end
end
