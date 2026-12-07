defmodule Guides.Journey do
  @moduledoc "Durable guided setup. Local matching and manual plans, without model calls."
  import Ecto.Query

  alias Guides.{
    Repo,
    Skills,
    Profiles,
    Goals,
    StudyPreferences,
    Learning,
    Journey.Draft,
    Accounts.Scope
  }

  @keys ~w(skills experience level kind goal targets minutes days detail source_text review_skills inferred_skills)
  @aliases %{
    "js" => "JavaScript",
    "ts" => "TypeScript",
    "postgres" => "PostgreSQL",
    "postgresql" => "PostgreSQL",
    "node" => "Node.js"
  }
  def get(%Scope{user: user}), do: Repo.get_by(Draft, user_id: user.id)

  def save(%Scope{user: user} = scope, data, stage, expected) do
    Repo.transaction(fn ->
      lock(user.id)
      current = get(scope)
      if version(current) != expected, do: Repo.rollback(:stale)
      clean = Map.take(data, @keys)

      unless stage in 0..7 and
               Enum.all?(clean, fn {key, value} ->
                 is_binary(value) and
                   case key do
                     "source_text" ->
                       byte_size(value) <= 100_000

                     key when key in ["skills", "review_skills", "inferred_skills"] ->
                       String.length(value) <= 2_500

                     _ ->
                       String.length(value) <= 2_000
                   end
               end),
             do: Repo.rollback(:invalid)

      clean =
        Map.put(
          clean,
          "_baseline",
          if(current, do: current.data["_baseline"] || %{}, else: baseline(scope))
        )

      clean =
        if current &&
             Map.take(current.data, ~w(skills experience level kind goal targets)) ==
               Map.take(clean, ~w(skills experience level kind goal targets)),
           do: Map.merge(clean, Map.take(current.data, ["_ai_requirements", "_ai_summary"])),
           else: clean

      changed = current && current.data != clean

      Ecto.Changeset.change(current || %Draft{user_id: user.id},
        data: clean,
        stage: stage,
        version: expected + 1,
        path_id: if(changed, do: nil, else: current && current.path_id)
      )
      |> Repo.insert_or_update!()
    end)
  end

  def skills(text, level \\ "unknown") do
    text
    |> String.split([",", "\n", ";"], trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.uniq_by(&String.downcase/1)
    |> Enum.map(fn original ->
      name = Map.get(@aliases, String.downcase(original), original)

      match =
        Enum.find(Skills.search(name), &(String.downcase(&1["name"]) == String.downcase(name)))

      %{
        "name" => if(match, do: match["name"], else: name),
        "skill_id" => match && match["id"],
        "original_text" => original,
        "level" => level
      }
    end)
    |> Enum.uniq_by(&String.downcase(&1["name"]))
  end

  def validate_stage(data, stage) do
    case stage do
      0 ->
        if String.trim(data["skills"] || "") != "" and length(skills(data["skills"])) <= 20,
          do: :ok,
          else: {:error, "Add a few skills, or write 'Just starting'. Use commas between skills."}

      1 ->
        if data["level"] in ~w(unknown beginner intermediate advanced) and
             String.trim(data["experience"] || "") != "",
           do: :ok,
           else:
             {:error, "Choose a familiarity level and tell us a little about your experience."}

      2 ->
        if data["kind"] in ~w(role project stack) and
             String.length(String.trim(data["goal"] || "")) in 3..500,
           do: :ok,
           else: {:error, "Choose a goal type and describe what you want to achieve."}

      3 ->
        if length(skills(data["targets"] || "")) in 1..20 and
             Enum.all?(skills(data["targets"] || ""), &(String.length(&1["name"]) <= 120)),
           do: :ok,
           else: {:error, "Add one to twenty skills to work toward, separated by commas."}

      4 ->
        if number(data["minutes"]) in 5..180,
          do: :ok,
          else: {:error, "Choose between 5 and 180 minutes."}

      5 ->
        if number(data["days"]) in 1..7, do: :ok, else: {:error, "Choose between 1 and 7 days."}

      _ ->
        :ok
    end
  end

  def plan(%Scope{user: user} = scope, expected, replace \\ false) do
    Repo.transaction(fn ->
      lock(user.id)
      draft = get(scope)
      if is_nil(draft) or draft.version != expected, do: Repo.rollback(:stale)

      if draft.path_id do
        case Learning.get_path(scope, draft.path_id) do
          {:ok, %{path: path}} -> %{path: path, draft: draft}
          _ -> Repo.rollback(:not_found)
        end
      else
        data = draft.data

        if not replace and data["_baseline"] != baseline(scope),
          do: Repo.rollback(:profile_changed)

        Enum.each(0..5, fn stage ->
          case validate_stage(data, stage) do
            :ok -> :ok
            {:error, reason} -> Repo.rollback(reason)
          end
        end)

        known =
          if String.downcase(String.trim(data["skills"])) == "just starting",
            do: [],
            else: skills(data["skills"])

        profile = Profiles.get(scope)

        unwrap(
          Profiles.confirm(
            scope,
            %{skills: known, experience: data["experience"], goal: data["goal"]},
            version(profile)
          )
        )

        requirements =
          data["_ai_requirements"] ||
            Enum.map(skills(data["targets"]), fn s ->
              %{
                "name" => s["name"],
                "skill_id" => s["skill_id"],
                "level" => "intermediate",
                "minutes" => 60,
                "criteria" => "Build a small example using #{s["name"]} and explain how it works."
              }
            end)

        goal =
          unwrap(
            Goals.save(
              scope,
              %{kind: data["kind"], title: data["goal"], requirements: requirements},
              version(Goals.get(scope))
            )
          )

        unwrap(
          StudyPreferences.save(
            scope,
            %{session_minutes: number(data["minutes"]), days_per_week: number(data["days"])},
            version(StudyPreferences.get(scope))
          )
        )

        path = unwrap(Goals.build_path(scope, goal.version))

        updated =
          Repo.update!(
            Ecto.Changeset.change(draft,
              path_id: path.id,
              stage: 7,
              version: draft.version + 1,
              data: Map.put(data, "_baseline", baseline(scope))
            )
          )

        %{path: path, draft: updated}
      end
    end)
  end

  def ai_context(data, "discover_skills"),
    do: %{
      "text" =>
        if(data["source_text"] in [nil, ""], do: data["skills"] || "", else: data["source_text"])
    }

  def ai_context(data, "plan_path"),
    do: %{
      "text" =>
        Jason.encode!(
          data
          |> Map.take(~w(skills experience kind goal targets minutes days))
          |> Map.put("experience_familiarity", data["level"])
          |> Map.put("skill_profile", skills(data["skills"] || ""))
        )
    }

  def apply_ai(scope, id, expected) do
    Repo.transaction(fn ->
      lock(scope.user.id)
      draft = get(scope)
      if is_nil(draft) or draft.version != expected, do: Repo.rollback(:stale)

      request =
        case Guides.AI.get_request(scope, id) do
          {:ok, %{status: "ready", operation: op} = r}
          when op in ["discover_skills", "plan_path"] ->
            r

          _ ->
            Repo.rollback(:not_ready)
        end

      if request.context != ai_context(draft.data, request.operation), do: Repo.rollback(:stale)

      {data, stage} =
        case request.operation do
          "discover_skills" ->
            names = Enum.map_join(request.result["skills"], ", ", & &1["name"])
            if names == "", do: Repo.rollback(:clarification_needed)

            data =
              if names != draft.data["skills"],
                do: Map.drop(draft.data, ["_ai_requirements", "_ai_summary"]),
                else: draft.data

            {Map.put(data, "skills", names), 1}

          "plan_path" ->
            requirements =
              Enum.map(request.result["requirements"], &Map.put(&1, "ai_generated", true))

            {draft.data
             |> Map.put("targets", Enum.map_join(requirements, ", ", & &1["name"]))
             |> Map.put("_ai_requirements", requirements)
             |> Map.put("_ai_summary", request.result["summary"]), draft.stage}
        end

      Repo.update!(
        Ecto.Changeset.change(draft,
          data: data,
          stage: stage,
          path_id: nil,
          version: expected + 1
        )
      )
    end)
  end

  defp baseline(scope),
    do: %{
      "profile" => version(Profiles.get(scope)),
      "goal" => version(Goals.get(scope)),
      "pace" => version(StudyPreferences.get(scope))
    }

  def version(nil), do: 0
  def version(record), do: record.version

  defp number(value) when is_binary(value) do
    case Integer.parse(value) do
      {n, ""} -> n
      _ -> nil
    end
  end

  defp number(_), do: nil
  defp unwrap({:ok, value}), do: value
  defp unwrap({:error, reason}), do: Repo.rollback(reason)

  defp lock(id),
    do: Repo.one!(from u in Guides.Accounts.User, where: u.id == ^id, lock: "FOR UPDATE")
end
