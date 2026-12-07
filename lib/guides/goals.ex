defmodule Guides.Goals do
  @moduledoc "Confirmed goal requirements and deterministic profile comparison; learner-reviewed manual or AI requirements."
  import Ecto.Query

  alias Guides.{
    Repo,
    Profiles,
    Skills,
    Accounts.Scope,
    Goals.Goal,
    Learning.Path,
    Learning.PathVersion
  }

  @levels %{"unknown" => -1, "beginner" => 0, "intermediate" => 1, "advanced" => 2}
  def get(%Scope{user: user}), do: Repo.get_by(Goal, user_id: user.id)

  def save(%Scope{user: user} = scope, attrs, expected) do
    Repo.transaction(fn ->
      lock(user.id)
      goal = get(scope)
      if if(goal, do: goal.version, else: 0) != expected, do: Repo.rollback(:stale)
      cs = Goal.changeset(goal || %Goal{user_id: user.id}, attrs)

      cs =
        cs
        |> Ecto.Changeset.put_change(:version, expected + 1)
        |> Ecto.Changeset.put_change(:path_id, nil)

      case Repo.insert_or_update(cs) do
        {:ok, goal} -> goal
        {:error, error} -> Repo.rollback(error)
      end
    end)
  end

  def valid_requirement?(r) when is_map(r) do
    name = r["name"]
    criteria = r["criteria"]
    minutes = r["minutes"]

    is_binary(name) and String.trim(name) != "" and String.length(name) <= 120 and
      r["level"] in ["beginner", "intermediate", "advanced"] and
      is_integer(minutes) and minutes in 1..600 and is_binary(criteria) and
      String.trim(criteria) != "" and String.length(criteria) <= 1000 and
      (is_nil(r["skill_id"]) or match?(%{"name" => ^name}, Skills.get(r["skill_id"])))
  end

  def valid_requirement?(_), do: false

  def gaps(scope, %Goal{user_id: owner} = goal) when owner == scope.user.id do
    profile = Profiles.get(scope)
    skills = if profile, do: profile.skills, else: []

    Enum.map(goal.requirements, fn r ->
      known =
        Enum.find(skills, fn s ->
          if r["skill_id"],
            do: s["skill_id"] == r["skill_id"],
            else: String.downcase(s["name"]) == String.downcase(r["name"])
        end)

      current = if known, do: known["level"], else: nil

      status =
        cond do
          is_nil(known) -> :missing
          current == "unknown" -> :confirm
          @levels[current] < @levels[r["level"]] -> :develop
          true -> :covered
        end

      %{requirement: r, current: current, status: status}
    end)
  end

  def gaps(_, _), do: []

  @doc "Compare the current profile only with the goal that produced this path."
  def gaps_for_path(%Scope{} = scope, path_id) do
    case get(scope) do
      %Goal{path_id: ^path_id} = goal when not is_nil(path_id) -> gaps(scope, goal)
      _ -> []
    end
  end

  def build_path(%Scope{user: user} = scope, expected, expected_profile_version \\ nil) do
    Repo.transaction(fn ->
      lock(user.id)
      profile = Profiles.get(scope)
      profile_version = if profile, do: profile.version, else: 0

      if expected_profile_version != nil && expected_profile_version != profile_version,
        do: Repo.rollback(:stale)

      goal = get(scope)
      if is_nil(goal) or goal.version != expected, do: Repo.rollback(:stale)

      gaps = Enum.reject(gaps(scope, goal), &(&1.status == :covered))
      if gaps == [], do: Repo.rollback(:no_gaps)

      steps =
        Enum.map(gaps, fn %{requirement: r} ->
          key =
            :crypto.hash(:sha256, r["name"])
            |> Base.encode16(case: :lower)
            |> binary_part(0, 16)

          %{
            "key" => "skill-" <> key,
            "title" => r["name"],
            "outcome" =>
              r["outcome"] || "Practice #{r["name"]} toward your selected #{r["level"]} level.",
            "why" => r["why"] || "You selected this requirement for: #{goal.title}",
            "criteria" => r["criteria"],
            "minutes" => r["minutes"],
            "requires" => []
          }
        end)

      cached = if goal.path_id, do: Guides.Learning.get_path(scope, goal.path_id)

      if match?({:ok, %{version: %{steps: ^steps}}}, cached) do
        {:ok, %{path: path}} = cached
        path
      else
        path =
          Repo.insert!(%Path{
            user_id: user.id,
            title: goal.title,
            goal: goal.title,
            source:
              if(Enum.all?(goal.requirements, &(&1["ai_generated"] == true)),
                do: "ai",
                else: "manual"
              )
          })

        Repo.insert!(%PathVersion{path_id: path.id, number: 1, steps: steps})
        Repo.update!(Ecto.Changeset.change(goal, path_id: path.id))
        path
      end
    end)
  end

  defp lock(id),
    do: Repo.one!(from u in Guides.Accounts.User, where: u.id == ^id, lock: "FOR UPDATE")
end
