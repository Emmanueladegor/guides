defmodule Guides.ProgressTest do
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

  test "explicit completion persists, duplicate has one effect, reopening keeps history", %{
    scope: s,
    path: p
  } do
    {:ok, _} = Learning.open_lesson(s, p.id, "values-and-functions")
    {:ok, before} = Learning.progress(s, p.id)
    assert before.completed == 0
    attrs = %{client_id: "complete-one", expected_version: 1}
    {:ok, a} = Learning.complete_step(s, p.id, "values-and-functions", attrs)
    {:ok, b} = Learning.complete_step(s, p.id, "values-and-functions", attrs)
    assert a.id == b.id
    {:ok, after_completion} = Learning.progress(s, p.id)
    assert after_completion.completed == 1
    assert after_completion.remaining_minutes == 50
    assert after_completion.next["key"] == "pattern-matching"

    {:ok, _} =
      Learning.reopen_step(s, p.id, "values-and-functions", %{
        client_id: "reopen-one",
        expected_version: 1
      })

    {:ok, reopened} = Learning.progress(s, p.id)
    assert reopened.completed == 0
    assert length(reopened.history) == 2

    assert {:error, :not_found} =
             Learning.complete_step(user_scope_fixture(), p.id, "values-and-functions", attrs)
  end

  test "revisions preserve matching completed work and archive changed criteria", %{
    scope: s,
    path: p
  } do
    {:ok, _} =
      Learning.complete_step(s, p.id, "values-and-functions", %{
        client_id: "one",
        expected_version: 1
      })

    steps = Learning.preview_steps() |> Enum.take(2)
    {:ok, version} = Learning.draft_revision(s, p.id, steps, 1)
    {:ok, still_active} = Learning.progress(s, p.id)
    assert still_active.total == 3
    {:ok, _} = Learning.accept_path(s, p.id, version.id, 2)
    {:ok, revised} = Learning.progress(s, p.id)
    assert revised.total == 2
    assert revised.completed == 1

    assert {:error, :stale} =
             Learning.complete_step(s, p.id, "pattern-matching", %{
               client_id: "old",
               expected_version: 1
             })

    [first, second] = steps
    changed = [Map.put(first, "criteria", "A changed criterion"), second]
    {:ok, version} = Learning.draft_revision(s, p.id, changed, 3)
    {:ok, _} = Learning.accept_path(s, p.id, version.id, 4)
    {:ok, changed_progress} = Learning.progress(s, p.id)
    assert changed_progress.completed == 0
    assert changed_progress.archived_completions == 1
  end
end
