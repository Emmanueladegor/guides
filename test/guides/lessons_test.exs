defmodule Guides.LessonsTest do
  use Guides.DataCase, async: true
  import Guides.AccountsFixtures
  alias Guides.Learning

  setup do
    scope = user_scope_fixture()
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: v}} = Learning.get_path(scope, path.id)
    {:ok, path} = Learning.accept_path(scope, path.id, v.id, 0)
    %{scope: scope, path: path}
  end

  test "lessons are saved once, scoped, and remember position", %{scope: s, path: p} do
    {:ok, a} = Learning.open_lesson(s, p.id, "values-and-functions")
    {:ok, b} = Learning.open_lesson(s, p.id, "values-and-functions")
    assert a.lesson.id == b.lesson.id
    assert Learning.current_path(s).last_step_key == "values-and-functions"

    assert {:error, :not_found} =
             Learning.open_lesson(user_scope_fixture(), p.id, "values-and-functions")

    assert {:error, :not_found} = Learning.open_lesson(s, p.id, "unknown")
  end

  test "quiz scoring is deterministic and retry idempotent", %{scope: s, path: p} do
    {:ok, %{lesson: lesson}} = Learning.open_lesson(s, p.id, "values-and-functions")
    assert {:ok, a} = Learning.score_quiz(s, lesson.id, %{"q1" => "b"}, "one")
    assert a.score == 1
    assert {:ok, b} = Learning.score_quiz(s, lesson.id, %{"q1" => "a"}, "one")
    assert a.id == b.id
    assert {:ok, c} = Learning.score_quiz(s, lesson.id, %{"q1" => "a"}, "two")
    assert c.score == 0
    assert {:error, :invalid_answers} = Learning.score_quiz(s, lesson.id, %{"q1" => "z"}, "three")

    assert {:error, :not_found} =
             Learning.score_quiz(user_scope_fixture(), lesson.id, %{"q1" => "b"}, "other")
  end

  test "evidence and offline coach messages persist without claiming review", %{scope: s, path: p} do
    {:ok, %{lesson: l}} = Learning.open_lesson(s, p.id, "values-and-functions")
    {:ok, e} = Learning.submit_evidence(s, l.id, "My code and reasoning", "e1")
    assert e.kind == "evidence"
    assert e.score == nil
    {:ok, _} = Learning.save_question(s, l.id, "Why is this immutable?", "q1")
    assert length(Learning.lesson_entries(s, l.id)) == 2
    assert Learning.lesson_entries(user_scope_fixture(), l.id) == []
  end
end
