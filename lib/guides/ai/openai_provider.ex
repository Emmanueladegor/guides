defmodule Guides.AI.OpenAIProvider do
  @behaviour Guides.AI.Provider
  @graph_path Path.expand("../../../skills.json", __DIR__)
  @external_resource @graph_path
  @skills @graph_path
          |> File.read!()
          |> Jason.decode!()
          |> Enum.map(&Map.take(&1, ["id", "name"]))

  @impl true
  def generate(operation, context, opts)
      when operation in ["discover_skills", "plan_path", "lesson"] do
    key = Keyword.get(opts, :api_key, System.get_env("OPENAI_API_KEY"))
    model = Keyword.get(opts, :model) || Application.get_env(:guides, :llm_model)

    if is_binary(key) and key != "" and is_binary(model) and model != "" do
      prompt = File.read!(Application.app_dir(:guides, "priv/prompts/#{operation}.txt"))

      schema =
        Application.app_dir(:guides, "priv/schemas/#{operation}.json")
        |> File.read!()
        |> Jason.decode!()

      payload = %{
        model: model,
        store: false,
        max_completion_tokens: 2000,
        reasoning_effort: "none",
        service_tier: "default",
        messages: [
          %{role: "system", content: prompt},
          %{
            role: "user",
            content: Jason.encode!(%{learner: Map.take(context, ["text"]), taxonomy: @skills})
          }
        ],
        response_format: %{
          type: "json_schema",
          json_schema: %{name: operation, strict: true, schema: schema}
        }
      }

      request_opts = [
        url: "https://api.openai.com/v1/chat/completions",
        auth: {:bearer, key},
        json: payload,
        retry: false,
        receive_timeout: 60_000
      ]

      request_opts =
        if opts[:plug], do: Keyword.put(request_opts, :plug, opts[:plug]), else: request_opts

      with :ok <- validate_cost_bounds(model, payload),
           :ok <- Guides.AI.Budget.reserve() do
        case Req.post(request_opts) do
          {:ok, %{status: 200, body: body}} -> decode(body)
          {:ok, %{status: 429}} -> {:error, :rate_limit}
          {:ok, %{status: status}} when status in [401, 403] -> {:error, :authentication}
          {:ok, %{status: status}} when status >= 500 -> {:error, :unavailable}
          {:ok, _} -> {:error, :invalid_request}
          {:error, %Req.TransportError{reason: :timeout}} -> {:error, :timeout}
          {:error, _} -> {:error, :unavailable}
        end
      end
    else
      {:error, :not_configured}
    end
  end

  def generate(_, _, _), do: {:error, :invalid_request}

  defp validate_cost_bounds(model, payload) do
    cond do
      model != "gpt-5.4-mini" -> {:error, :unsupported_model}
      byte_size(Jason.encode!(payload)) > 32_000 -> {:error, :input_too_large}
      true -> :ok
    end
  end

  defp decode(%{"choices" => [%{"message" => %{"refusal" => refusal}} | _]})
       when is_binary(refusal), do: {:error, :refusal}

  defp decode(
         %{"choices" => [%{"finish_reason" => "stop", "message" => %{"content" => content}} | _]} =
           body
       )
       when is_binary(content) do
    case Jason.decode(content) do
      {:ok, data} when is_map(data) ->
        {:ok, data,
         Map.take(body["usage"] || %{}, ["prompt_tokens", "completion_tokens", "total_tokens"])}

      _ ->
        {:error, :invalid_output}
    end
  end

  defp decode(%{"choices" => [%{"finish_reason" => "length"} | _]}), do: {:error, :output_limit}

  defp decode(_), do: {:error, :invalid_output}
end
