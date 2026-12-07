defmodule Guides.StudyPreferences do
  @moduledoc "Account-owned learning pace; estimates never mutate paths or progress."
  import Ecto.Query
  alias Guides.{Repo, Accounts.Scope, StudyPreferences.Preference}

  def get(%Scope{user: user}), do: Repo.get_by(Preference, user_id: user.id)

  def save(%Scope{user: user} = scope, attrs, expected_version) do
    Repo.transaction(fn ->
      Repo.one!(from u in Guides.Accounts.User, where: u.id == ^user.id, lock: "FOR UPDATE")
      current = get(scope)
      if if(current, do: current.version, else: 0) != expected_version, do: Repo.rollback(:stale)

      changeset =
        Preference.changeset(current || %Preference{user_id: user.id}, attrs)
        |> Ecto.Changeset.put_change(:version, expected_version + 1)

      case Repo.insert_or_update(changeset) do
        {:ok, saved} -> saved
        {:error, changeset} -> Repo.rollback(changeset)
      end
    end)
  end

  @doc "A suggested timebox, not a timer or a claim that practice is complete."
  def session_plan(%{"minutes" => minutes}, %{session_minutes: session})
      when is_integer(minutes) and minutes > 0 and is_integer(session) and session > 0 do
    %{minutes: min(minutes, session), sessions: div(minutes + session - 1, session)}
  end

  def session_plan(_, _), do: nil

  def estimate(_, nil), do: nil

  def estimate(minutes, %{session_minutes: session, days_per_week: days})
      when is_integer(minutes) and minutes >= 0 do
    sessions = div(minutes + session - 1, session)
    %{sessions: sessions, weeks: div(sessions + days - 1, days)}
  end
end
