defmodule Guides.Profiles do
  @moduledoc "User-confirmed skills and goal intent with optimistic edit protection."
  import Ecto.Query
  alias Guides.{Repo, Accounts.Scope, Profiles.Profile}
  def get(%Scope{user: user}), do: Repo.get_by(Profile, user_id: user.id)

  def confirm(%Scope{user: user} = scope, attrs, expected_version) do
    Repo.transaction(fn ->
      Repo.one!(from u in Guides.Accounts.User, where: u.id == ^user.id, lock: "FOR UPDATE")
      current = get(scope)
      version = if current, do: current.version, else: 0
      if version != expected_version, do: Repo.rollback(:stale)

      changeset =
        Profile.changeset(current || %Profile{user_id: user.id}, attrs)
        |> Ecto.Changeset.put_change(:version, version + 1)

      case Repo.insert_or_update(changeset) do
        {:ok, profile} -> profile
        {:error, changeset} -> Repo.rollback(changeset)
      end
    end)
  end
end
