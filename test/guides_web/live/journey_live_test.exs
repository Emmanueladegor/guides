defmodule GuidesWeb.JourneyLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  setup :register_and_log_in_user

  test "autosave acknowledges persisted values and reports conflicting writes", %{conn: conn} do
    {:ok, first, _} = live(conn, "/start")
    {:ok, stale, _} = live(conn, "/start")
    first |> form("#journey-form", journey: %{skills: "React"}) |> render_change()
    assert_push_event(first, "journey-saved", %{values: %{"skills" => "React"}})

    assert has_element?(
             first,
             "#journey-save-status[phx-update=ignore][phx-hook=JourneySaveStatus]"
           )

    stale |> form("#journey-form", journey: %{skills: "SQL"}) |> render_change()
    assert_push_event(stale, "journey-save-failed", %{})
    refute_push_event(stale, "journey-saved", %{})
  end

  test "setup checks follow completed chapters and clear when going back", %{conn: conn} do
    {:ok, view, _} = live(conn, "/start")
    refute has_element?(view, ".journey-stages .is-done")
    view |> form("#journey-form", journey: %{skills: "SQL"}) |> render_submit()
    view |> element("button[phx-value-field=level][phx-value-choice=beginner]") |> render_click()
    view |> form("#journey-form", journey: %{experience: "Built a report"}) |> render_submit()
    assert has_element?(view, ".journey-stages .is-done", "Skills")
    assert has_element?(view, ".desktop-journey-map .map-done .map-check")
    assert has_element?(view, ".mobile-journey-map .map-done .map-check")
    view |> element(".journey-header button[phx-click=back]") |> render_click()
    refute has_element?(view, ".journey-stages .is-done")
    refute has_element?(view, ".map-done")
  end

  test "step answers survive closing and reload; acceptance opens a classroom", %{conn: conn} do
    {:ok, view, _} = live(conn, "/start")

    for values <- [
          %{skills: "JS, SQL"},
          %{experience: "Built a small site"},
          %{goal: "Build an Elixir API"},
          %{targets: "Elixir, Phoenix"},
          %{minutes: "20"},
          %{days: "3"}
        ] do
      if Map.has_key?(values, :experience),
        do:
          view
          |> element("button[phx-value-field=level][phx-value-choice=beginner]")
          |> render_click()

      if Map.has_key?(values, :goal),
        do:
          view
          |> element("button[phx-value-field=kind][phx-value-choice=stack]")
          |> render_click()

      view |> form("#journey-form", journey: values) |> render_submit()
    end

    assert has_element?(view, "#journey-review", "JavaScript")
    assert has_element?(view, ".journey-stages .is-done", "Skills")
    assert has_element?(view, ".journey-stages .is-done", "Goal")
    assert has_element?(view, ".journey-stages .current", "Your path")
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

  test "single choices save before advancing and resume the detail question", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/start")
    view |> form("#journey-form", journey: %{skills: "SQL"}) |> render_submit()

    view
    |> element("button[phx-value-field=level][phx-value-choice=beginner]")
    |> render_click(%{"value" => ""})

    assert has_element?(view, "#journey_experience")
    refute has_element?(view, "button[phx-value-field=level]")
    {:ok, resumed, _} = live(conn, "/start")
    assert has_element?(resumed, "#journey_experience")
    draft = Guides.Journey.get(Guides.Accounts.Scope.for_user(user))
    assert draft.data["level"] == "beginner"
    assert draft.data["detail"] == "experience"
    refute has_element?(resumed, "#journey-recommendation")
  end

  test "choice events cannot skip steps or submit unsupported values", %{conn: conn} do
    {:ok, view, _} = live(conn, "/start")
    render_click(view, "choose", %{"field" => "days", "choice" => "3", "value" => ""})
    assert has_element?(view, "#journey_skills")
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
