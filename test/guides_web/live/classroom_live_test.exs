defmodule GuidesWeb.ClassroomLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Guides.{Learning, Accounts.Scope}
  setup :register_and_log_in_user

  setup %{user: user} do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: v}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, v.id, 0)
    %{path: path, scope: scope}
  end

  test "classroom keeps answer explanation hidden until an attempt and saves exercise", %{
    conn: conn,
    path: path
  } do
    {:ok, view, html} = live(conn, "/learn/#{path.id}/values-and-functions")
    assert has_element?(view, "#lesson-code")
    assert has_element?(view, "#lesson-content[phx-hook=LessonPosition][data-lesson-key]")
    assert has_element?(view, "#lesson-content h1[tabindex=\"-1\"]")
    refute html =~ "Calling it does not change the value bound to original."
    view |> form("#quiz-form", answers: %{q1: "b"}) |> render_submit()
    assert has_element?(view, "#quiz-feedback", "1 / 1")
    assert render(view) =~ "Calling it does not change the value bound to original."
    view |> form("#evidence-form", evidence: %{text: "My triple function"}) |> render_submit()
    assert has_element?(view, "#lesson-history", "Saved exercise · not reviewed")
    {:ok, resumed, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    assert render(resumed) =~ "My triple function"
  end

  test "outline progress updates on completion and reopening", %{conn: conn, path: path} do
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    assert has_element?(view, "#classroom-progress", "0 of 3")
    assert has_element?(view, "#lesson-position", "Lesson 1 of 3")
    assert has_element?(view, "a[href='#lesson-practice']", "Practice")
    view |> element("#complete-step") |> render_click()
    assert has_element?(view, "#classroom-progress", "1 of 3")
    assert has_element?(view, "#lesson-outline", "Completed")
    view |> element("#reopen-step") |> render_click()
    assert has_element?(view, "#classroom-progress", "0 of 3")
  end

  test "workspace board resumes an accepted lesson and shows the saved goal", %{
    conn: conn,
    path: path,
    scope: scope
  } do
    {:ok, _} =
      Guides.Goals.save(scope, %{kind: "project", title: "Build a different saved goal"}, 0)

    {:ok, view, _} = live(conn, "/workspace?panel=board")
    assert has_element?(view, "#learning-board", "Build a different saved goal")

    assert has_element?(
             view,
             "#board-resume[href='/learn/#{path.id}/values-and-functions']",
             "Resume learning"
           )
  end

  test "offline coach saves question and no fake response", %{conn: conn, path: path} do
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    view |> form("#coach-form", coach: %{text: "Help me understand"}) |> render_submit()
    assert has_element?(view, "#lesson-history", "Help me understand")
    assert has_element?(view, "#coach-status", "AI is disconnected")
  end

  test "replayed submissions retain their operation token", %{
    conn: conn,
    path: path,
    scope: scope
  } do
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    token = Ecto.UUID.generate()
    payload = %{"operation_token" => token, "answers" => %{"q1" => "b"}}
    render_submit(view, "quiz", payload)
    render_submit(view, "quiz", payload)
    {:ok, data} = Learning.open_lesson(scope, path.id, "values-and-functions")
    entries = Learning.lesson_entries(scope, data.lesson.id)
    assert Enum.count(entries, &(&1.kind == "quiz")) == 1
    render_submit(view, "quiz", %{payload | "operation_token" => Ecto.UUID.generate()})
    assert Enum.count(Learning.lesson_entries(scope, data.lesson.id), &(&1.kind == "quiz")) == 2

    for {action, field} <- [{"evidence", "evidence"}, {"coach", "coach"}] do
      payload = %{"operation_token" => Ecto.UUID.generate(), field => %{"text" => "Saved once"}}
      render_submit(view, action, payload)
      render_submit(view, action, payload)
    end

    payload = %{"operation_token" => Ecto.UUID.generate()}
    render_click(view, "complete", payload)
    render_click(view, "complete", payload)
    entries = Learning.lesson_entries(scope, data.lesson.id)

    for kind <- ["evidence", "question", "completion"],
        do: assert(Enum.count(entries, &(&1.kind == kind)) == 1)
  end
end
