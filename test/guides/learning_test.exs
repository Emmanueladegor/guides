defmodule Guides.LearningTest do
  use Guides.DataCase, async: true
  import Guides.AccountsFixtures
  alias Guides.Learning

  test "opening a sample draft never accepts it and totals equal step estimates" do
    scope = user_scope_fixture()
    assert {:ok, path} = Learning.create_preview(scope)
    assert {:ok, %{path: fetched, version: version}} = Learning.get_path(scope, path.id)
    assert fetched.active_version == nil
    assert Learning.total_minutes(version.steps) == 70
    assert {:ok, accepted} = Learning.accept_path(scope, path.id, version.id, 0)
    assert accepted.active_version == 1
    assert {:error, :stale} = Learning.accept_path(scope, path.id, version.id, 0)
  end

  test "foreign or malformed path identities never expose records" do
    owner = user_scope_fixture()
    stranger = user_scope_fixture()
    {:ok, path} = Learning.create_preview(owner)
    assert {:error, :not_found} = Learning.get_path(stranger, path.id)
    assert {:error, :not_found} = Learning.get_path(owner, "not-a-uuid")
    {:ok, %{version: version}} = Learning.get_path(owner, path.id)
    assert {:error, :not_found} = Learning.accept_path(stranger, path.id, version.id, 0)
  end

  test "path validation rejects cycles, forward prerequisites and invalid effort" do
    steps = Learning.preview_steps()
    assert :ok = Learning.validate_steps(steps)
    [first | rest] = steps

    assert {:error, :invalid_steps} =
             Learning.validate_steps([Map.put(first, "minutes", -1) | rest])

    assert {:error, :invalid_steps} =
             Learning.validate_steps([Map.put(first, "requires", ["pattern-matching"]) | rest])

    assert {:error, :invalid_steps} = Learning.validate_steps([first, first])
  end

  test "accepting a revision retains the selected path flag" do
    scope = user_scope_fixture()
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: version}} = Learning.get_path(scope, path.id)
    {:ok, accepted} = Learning.accept_path(scope, path.id, version.id, 0)

    {:ok, _} =
      Learning.draft_revision(scope, path.id, Enum.take(version.steps, 2), accepted.revision)

    {:ok, data} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, data.version.id, data.path.revision)
    assert Learning.current_path(scope).selected
  end
end
