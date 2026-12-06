defmodule Guides.AI.Validator do
  @graph_path Path.expand("../../../skills.json", __DIR__)
  @external_resource @graph_path
  @ids @graph_path |> File.read!() |> Jason.decode!() |> Enum.map(& &1["id"]) |> MapSet.new()

  def validate("discover_skills", %{"question" => question, "skills" => skills} = data, _context)
      when is_binary(question) and is_list(skills) do
    if String.trim(question) != "" and String.length(question) <= 2_000 and
         length(skills) <= 20 and Enum.all?(skills, &valid_skill?/1) do
      {:ok, Map.take(data, ["question", "skills"])}
    else
      {:error, :invalid_output}
    end
  end

  def validate(_, _, _), do: {:error, :invalid_output}

  defp valid_skill?(%{"name" => name, "original" => original, "skill_id" => id, "level" => level}) do
    is_binary(name) and String.trim(name) != "" and is_binary(original) and
      String.length(name) <= 120 and String.length(original) <= 500 and
      (is_nil(id) or MapSet.member?(@ids, id)) and
      level in ["unknown", "beginner", "intermediate", "advanced"]
  end

  defp valid_skill?(_), do: false
end
