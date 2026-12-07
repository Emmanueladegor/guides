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

  test "timed activity and transfer explanation survive saved work without completing the lesson",
       %{conn: conn, scope: scope, path: path} do
    {:ok, data} = Learning.open_lesson(scope, path.id, "values-and-functions")

    content =
      Map.merge(data.lesson.content, %{
        "transfers" => [
          %{
            "source_skill" => "JavaScript",
            "carries_over" => "Function inputs carry over",
            "new_learning" => "Learn pattern matching"
          }
        ],
        "session_activity" => %{
          "title" => "Write double/1",
          "steps" => [
            %{
              "minutes" => 20,
              "instruction" => "Write double/1, run it with 2 and save the output"
            }
          ],
          "done_when" => "Function and output saved",
          "resume" => "Try a negative number next"
        }
      })

    data.lesson |> Ecto.Changeset.change(content: content) |> Guides.Repo.update!()
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    assert has_element?(view, "#lesson-transfers", "Function inputs carry over")
    assert has_element?(view, "#session-activity", "20-minute activity")
    assert has_element?(view, "#session-activity", "Try a negative number next")

    view
    |> form("#evidence-form", evidence: %{text: "double(2) returned 4; next try -1"})
    |> render_submit()

    {:ok, resumed, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    assert has_element?(resumed, "#session-activity", "Write double/1")
    assert has_element?(resumed, "#lesson-history", "Saved exercise")
    assert has_element?(resumed, "#classroom-progress", "0 of 3")
  end

  test "quiz selections retain inline results, reset on editing and restore on reload", %{
    conn: conn,
    path: path
  } do
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    view |> form("#quiz-form", answers: %{q1: "a"}) |> render_submit()
    assert has_element?(view, ".quiz-option.is-incorrect input[value=a][checked]")
    assert has_element?(view, ".quiz-option.is-incorrect .hero-x-circle")
    view |> form("#quiz-form", answers: %{q1: "b"}) |> render_change()
    refute has_element?(view, ".quiz-option.is-incorrect")
    refute has_element?(view, ".quiz-option.is-correct")
    view |> form("#quiz-form", answers: %{q1: "b"}) |> render_submit()
    assert has_element?(view, ".quiz-option.is-correct input[value=b][checked]")
    assert has_element?(view, ".quiz-option.is-correct .hero-check-circle")
    {:ok, resumed, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    assert has_element?(resumed, ".quiz-option.is-correct input[value=b][checked]")
  end

  test "final lesson explains the end of the path and points to completion", %{
    conn: conn,
    path: path,
    scope: scope
  } do
    {:ok, %{version: version}} = Learning.get_path(scope, path.id)
    last = List.last(version.steps)
    {:ok, view, _} = live(conn, "/learn/#{path.id}/#{last["key"]}")
    assert has_element?(view, "#path-end-note", "last lesson")
    assert has_element?(view, ".lesson-footer a[href='#lesson-completion']", "Review completion")
    view |> element("#complete-step") |> render_click()
    refute has_element?(view, ".lesson-footer a[href='#lesson-completion']")
    assert has_element?(view, ".lesson-footer a", "View progress")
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

  test "saved work filters keep new submissions visible in the right category", %{
    conn: conn,
    path: path
  } do
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    view |> form("#evidence-form", evidence: %{text: "Exercise evidence"}) |> render_submit()
    view |> form("#coach-form", coach: %{text: "Explain this example"}) |> render_submit()
    view |> element("#history-filter-question") |> render_click()
    assert has_element?(view, "#lesson-history", "Explain this example")
    refute has_element?(view, "#lesson-history", "Exercise evidence")
    view |> form("#evidence-form", evidence: %{text: "Second exercise"}) |> render_submit()
    refute has_element?(view, "#lesson-history", "Second exercise")
    view |> element("#history-filter-evidence") |> render_click()
    assert has_element?(view, "#lesson-history", "Second exercise")
    assert has_element?(view, "#history-filter-evidence[aria-pressed=true]")
    view |> element("#history-filter-activity") |> render_click()
    assert has_element?(view, "#history-empty", "No activity yet")
    view |> element("#complete-step") |> render_click()
    assert has_element?(view, "#lesson-history", "Completed")
    refute has_element?(view, "#history-empty")
    render_patch(view, "/learn/#{path.id}/pattern-matching")
    assert has_element?(view, "#history-filter-all[aria-pressed=true]")
    refute has_element?(view, "#lesson-history", "Exercise evidence")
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

  test "lesson drafts survive navigation and saved exercises can be restored safely", %{
    conn: conn,
    path: path,
    scope: scope
  } do
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")

    view
    |> form("#evidence-form", evidence: %{text: "Unfinished first lesson"})
    |> render_change()

    render_patch(view, "/learn/#{path.id}/pattern-matching")
    refute has_element?(view, "#evidence_text", "Unfinished first lesson")
    render_patch(view, "/learn/#{path.id}/values-and-functions")
    assert has_element?(view, "#evidence_text", "Unfinished first lesson")
    view |> form("#evidence-form", evidence: %{text: "Saved first lesson"}) |> render_submit()
    {:ok, data} = Learning.open_lesson(scope, path.id, "values-and-functions")
    [entry] = Learning.lesson_entries(scope, data.lesson.id)

    view
    |> element("button[phx-click='restore_exercise'][phx-value-id='#{entry.id}']")
    |> render_click()

    assert has_element?(view, "#evidence_text", "Saved first lesson")
    render_click(view, "restore_exercise", %{id: entry.id})
    assert render(view) =~ "Save or clear your current draft"
    render_click(view, "restore_exercise", %{id: Ecto.UUID.generate()})
    assert has_element?(view, "#evidence_text", "Saved first lesson")
  end

  test "restoration rejects evidence from another lesson and finished board has no resume", %{
    conn: conn,
    path: path,
    scope: scope
  } do
    {:ok, other} = Learning.open_lesson(scope, path.id, "pattern-matching")

    {:ok, entry} =
      Learning.submit_evidence(
        scope,
        other.lesson.id,
        "Different lesson work",
        Ecto.UUID.generate()
      )

    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    render_click(view, "restore_exercise", %{id: entry.id})
    assert render(view) =~ "unavailable in this lesson"
    refute has_element?(view, "#evidence_text", "Different lesson work")
    {:ok, %{version: version}} = Learning.get_path(scope, path.id)

    for step <- version.steps do
      {:ok, _} =
        Learning.complete_step(scope, path.id, step["key"], %{
          expected_version: 1,
          client_id: Ecto.UUID.generate()
        })
    end

    {:ok, board, _} = live(conn, "/workspace?panel=board")
    assert has_element?(board, "#board-finished", "Review your work")
    refute has_element?(board, "#board-resume")
  end

  test "offline coach saves question and no fake response", %{conn: conn, path: path} do
    {:ok, view, _} = live(conn, "/learn/#{path.id}/values-and-functions")
    view |> form("#coach-form", coach: %{text: "Help me understand"}) |> render_submit()
    assert has_element?(view, "#lesson-history", "Help me understand")
    assert has_element?(view, "#coach-status", "Live tutoring is not connected yet")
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
