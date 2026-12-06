defmodule Guides.Skills do
  @moduledoc "Read-only starter taxonomy; parent categories are not prerequisites."
  @graph_path Path.expand("../../skills.json", __DIR__)
  @external_resource @graph_path
  @graph @graph_path |> File.read!() |> Jason.decode!()
  def search(query) do
    query = String.downcase(String.trim(query))

    if query == "",
      do: [],
      else:
        Enum.filter(@graph, &String.contains?(String.downcase(&1["name"]), query)) |> Enum.take(8)
  end

  def get(id), do: Enum.find(@graph, &(&1["id"] == id))

  def valid_profile_skill?(
        %{"name" => name, "original_text" => original, "level" => level} = skill
      ) do
    id = skill["skill_id"]

    is_binary(name) and String.trim(name) != "" and String.length(name) <= 120 and
      is_binary(original) and String.length(original) <= 500 and
      level in ["unknown", "beginner", "intermediate", "advanced"] and
      (is_nil(id) or match?(%{"name" => ^name}, get(id)))
  end

  def valid_profile_skill?(_), do: false
end
