defmodule Guides.Learning do
  @moduledoc "Owned, versioned learning paths. Preview content is explicitly authored, never AI output."
  import Ecto.Query
  alias Guides.{Repo, Accounts.Scope}
  alias Guides.Learning.{Path, PathVersion}

  def current_path(%Scope{user: user}), do: Repo.get_by(Path, user_id: user.id)

  def create_preview(%Scope{user: user} = scope) do
    Repo.transaction(fn ->
      lock_user(user.id)
      current_path(scope) || create_preview_path(user.id)
    end)
  end

  defp create_preview_path(user_id) do
    path =
      Repo.insert!(%Path{
        user_id: user_id,
        title: "Your first steps in Elixir",
        goal: "Write and test a small Elixir function using pattern matching and pipelines.",
        source: "preview"
      })

    Repo.insert!(%PathVersion{path_id: path.id, number: 1, steps: preview_steps()})
    path
  end

  def get_path(%Scope{user: user}, id) do
    with {:ok, id} <- Ecto.UUID.cast(id),
         %Path{} = path <- Repo.get_by(Path, id: id, user_id: user.id),
         %PathVersion{} = version <-
           Repo.one(
             from v in PathVersion, where: v.path_id == ^id, order_by: [desc: v.number], limit: 1
           ) do
      {:ok, %{path: path, version: version}}
    else
      _ -> {:error, :not_found}
    end
  end

  def accept_path(%Scope{user: user} = scope, path_id, version_id, expected_revision) do
    Repo.transaction(fn ->
      lock_user(user.id)

      case get_path(scope, path_id) do
        {:ok, %{path: path, version: version}} ->
          if path.revision != expected_revision or version.id != version_id,
            do: Repo.rollback(:stale)

          if validate_steps(version.steps) != :ok, do: Repo.rollback(:invalid_steps)

          path
          |> Ecto.Changeset.change(active_version: version.number, revision: path.revision + 1)
          |> Repo.update!()

        _ ->
          Repo.rollback(:not_found)
      end
    end)
  end

  def total_minutes(steps), do: Enum.sum(Enum.map(steps, & &1["minutes"]))

  def validate_steps(steps) when is_list(steps) and length(steps) in 1..40 do
    result =
      Enum.reduce_while(steps, MapSet.new(), fn step, seen ->
        if valid_step?(step, seen),
          do: {:cont, MapSet.put(seen, step["key"])},
          else: {:halt, :invalid}
      end)

    if result == :invalid, do: {:error, :invalid_steps}, else: :ok
  end

  def validate_steps(_), do: {:error, :invalid_steps}

  defp valid_step?(s, seen) when is_map(s) do
    key = s["key"]

    is_binary(key) and Regex.match?(~r/\A[a-z0-9-]{1,80}\z/, key) and
      not MapSet.member?(seen, key) and
      Enum.all?(
        ["title", "outcome", "why", "criteria"],
        &(is_binary(s[&1]) and String.trim(s[&1]) != "" and String.length(s[&1]) <= 3000)
      ) and
      is_integer(s["minutes"]) and s["minutes"] in 1..600 and is_list(s["requires"]) and
      Enum.all?(s["requires"], &MapSet.member?(seen, &1))
  end

  defp valid_step?(_, _), do: false

  defp lock_user(id),
    do: Repo.one!(from u in Guides.Accounts.User, where: u.id == ^id, lock: "FOR UPDATE")

  def preview_steps do
    [
      %{
        "key" => "values-and-functions",
        "title" => "Think in values and functions",
        "minutes" => 20,
        "requires" => [],
        "outcome" => "Write a pure function that transforms a value.",
        "why" =>
          "A small function gives you a concrete starting point for functional programming.",
        "criteria" =>
          "Write a function that doubles a number and explain why its input is unchanged."
      },
      %{
        "key" => "pattern-matching",
        "title" => "Let the shape guide the code",
        "minutes" => 25,
        "requires" => ["values-and-functions"],
        "outcome" => "Handle success and error tuples with pattern matching.",
        "why" =>
          "Pattern matching makes different outcomes explicit without hidden control flow.",
        "criteria" =>
          "Handle both {:ok, value} and {:error, reason} and explain what each clause returns."
      },
      %{
        "key" => "pipelines-and-tests",
        "title" => "Connect the pieces, prove the result",
        "minutes" => 25,
        "requires" => ["pattern-matching"],
        "outcome" => "Compose a small pipeline and check it with ExUnit.",
        "why" => "Tests make your progress observable and protect the behavior you intended.",
        "criteria" =>
          "Build a pipeline that transforms a list and write an assertion for its output."
      }
    ]
  end
end
