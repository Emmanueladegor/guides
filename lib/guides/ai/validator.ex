defmodule Guides.AI.Validator do
  @graph_path Path.expand("../../../skills.json", __DIR__)
  @external_resource @graph_path
  @ids @graph_path |> File.read!() |> Jason.decode!() |> Enum.map(& &1["id"]) |> MapSet.new()

  def validate("discover_skills", %{"question" => question, "skills" => skills} = data, context)
      when is_binary(question) and is_list(skills) do
    if String.trim(question) != "" and String.length(question) <= 2_000 and
         length(skills) <= 20 and Enum.all?(skills, &valid_skill?/1) do
      {:ok,
       data
       |> Map.take(["question", "skills"])
       |> Map.put(
         "skills",
         skills
         |> Enum.reject(
           &(goal_only?(&1, context) or Guides.AI.SkillInput.contact?(&1["name"]) or
               Guides.AI.SkillInput.contact?(&1["original"]))
         )
         |> Enum.uniq_by(&String.downcase(&1["name"]))
         |> Enum.map(fn skill ->
           if skill["basis"] == "inferred", do: Map.put(skill, "level", "unknown"), else: skill
         end)
       )}
    else
      {:error, :invalid_output}
    end
  end

  def validate("plan_path", %{"summary" => summary, "requirements" => requirements} = data, _)
      when is_list(requirements) do
    # Catalogue IDs are the identity; display labels are owned by our taxonomy.
    requirements = Enum.map(requirements, &canonical_requirement/1)
    data = Map.put(data, "requirements", requirements)

    if text?(summary, 2000) and is_list(requirements) and length(requirements) in 1..6 and
         Enum.all?(
           requirements,
           &(Guides.Goals.valid_requirement?(&1) and text?(&1["why"], 1000) and
               text?(&1["outcome"], 1000))
         ) and
         length(Enum.uniq_by(requirements, &String.downcase(&1["name"]))) == length(requirements),
       do: {:ok, Map.take(data, ["summary", "requirements"])},
       else: {:error, :invalid_output}
  end

  def validate("lesson", %{"quiz" => quiz} = data, _) do
    if Enum.all?(~w(explanation walkthrough exercise), &text?(data[&1], 12000)) and
         is_binary(data["code"]) and byte_size(data["code"]) <= 12000 and is_list(quiz) and
         length(quiz) in 1..3 and
         Enum.all?(quiz, &valid_question?/1) and
         length(Enum.uniq_by(quiz, & &1["id"])) == length(quiz),
       do: {:ok, Map.take(data, ~w(explanation code walkthrough exercise quiz))},
       else: {:error, :invalid_output}
  end

  def validate(_, _, _), do: {:error, :invalid_output}

  defp canonical_requirement(%{"skill_id" => id} = requirement) when is_integer(id) do
    case Guides.Skills.get(id) do
      %{"name" => name} -> Map.put(requirement, "name", name)
      _ -> requirement
    end
  end

  defp canonical_requirement(requirement), do: requirement

  # Defense in depth for explicit aspirational clauses. Ambiguous skills remain proposals.
  defp goal_only?(skill, %{"text" => text}) do
    clauses = String.split(text, ~r/[.!?;]|\b(?:and|but|however|whereas)\b/i)

    mentions =
      Enum.filter(
        clauses,
        &String.contains?(String.downcase(&1), String.downcase(skill["original"]))
      )

    mentions != [] and
      Enum.all?(
        mentions,
        &Regex.match?(
          ~r/\b(want|would like|hope|plan|aim|wish|goal|interested|need)\b.*\b(learn|study|try|become|build|move|switch)\b/i,
          &1
        )
      )
  end

  defp goal_only?(_, _), do: false
  defp text?(s, max), do: is_binary(s) and String.trim(s) != "" and String.length(s) <= max

  defp valid_question?(%{
         "id" => id,
         "question" => q,
         "options" => opts,
         "answer" => answer,
         "explanation" => explanation
       })
       when is_list(opts) do
    text?(id, 40) and text?(q, 1000) and text?(explanation, 2000) and length(opts) in 2..4 and
      Enum.all?(opts, &(is_map(&1) and text?(&1["id"], 40) and text?(&1["label"], 1000))) and
      length(Enum.uniq_by(opts, & &1["id"])) == length(opts) and
      Enum.any?(opts, &(&1["id"] == answer))
  end

  defp valid_question?(_), do: false

  defp valid_skill?(%{"name" => name, "original" => original, "skill_id" => id, "level" => level}) do
    is_binary(name) and String.trim(name) != "" and is_binary(original) and
      String.length(name) <= 120 and String.length(original) <= 500 and
      (is_nil(id) or MapSet.member?(@ids, id)) and
      level in ["unknown", "beginner", "intermediate", "advanced"]
  end

  defp valid_skill?(_), do: false
end
