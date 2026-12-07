defmodule Guides.AI.LessonActivity do
  @moduledoc "Validate generated learning connections and bounded session actions."

  def valid?(data, context) do
    with {:ok, learner} <- Jason.decode(Map.get(context, "text", "{}")),
         true <- is_map(learner),
         transfers when is_list(transfers) <- data["transfers"],
         activity when is_map(activity) <- data["session_activity"] do
      skills = Map.get(learner, "skills", [])
      budget = Map.get(learner, "session_minutes", 20)

      is_list(skills) and length(transfers) <= 3 and
        Enum.all?(transfers, &valid_transfer?(&1, skills)) and valid_activity?(activity, budget)
    else
      _ -> false
    end
  end

  defp valid_transfer?(%{"source_skill" => source} = transfer, skills) do
    Enum.any?(skills, &(is_map(&1) and &1["name"] == source)) and
      Enum.all?(~w(source_skill carries_over new_learning), &text?(transfer[&1], 800))
  end

  defp valid_transfer?(_, _), do: false

  defp valid_activity?(%{"steps" => steps} = activity, budget)
       when is_list(steps) and is_integer(budget) and budget in 5..180 do
    length(steps) in 2..4 and
      Enum.all?(~w(title done_when resume), &text?(activity[&1], 1000)) and
      Enum.all?(steps, fn
        %{"minutes" => minutes, "instruction" => instruction} ->
          is_integer(minutes) and minutes > 0 and text?(instruction, 1200)

        _ ->
          false
      end) and Enum.sum(Enum.map(steps, & &1["minutes"])) <= budget
  end

  defp valid_activity?(_, _), do: false

  defp text?(text, limit),
    do: is_binary(text) and String.trim(text) != "" and String.length(text) <= limit
end
