defmodule Guides.AI.GenerateWorker do
  use Oban.Worker, queue: :generation, max_attempts: 2
  alias Guides.{Repo, AI.AgentRequest}
  import Ecto.Changeset

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"request_id" => id}, attempt: attempt}) do
    case Repo.get(AgentRequest, id) do
      nil -> :ok
      %{status: status} when status in ["ready", "failed", "superseded"] -> :ok
      request -> generate(request, attempt)
    end
  end

  # Contain adapter failures at the external boundary. Database and process failures
  # remain visible to Oban and supervision; do not rescue the whole job.
  defp call_provider(provider, request) do
    case provider.generate(request.operation, request.context, model: request.model) do
      {:ok, data, usage} when is_map(data) and is_map(usage) -> {:ok, data, usage}
      {:error, category} when is_atom(category) -> {:error, category}
      _ -> {:error, :provider_error}
    end
  rescue
    _ -> {:error, :provider_error}
  end

  defp generate(request, attempt) do
    request = request |> change(status: "running", attempts: attempt) |> Repo.update!()
    provider = Application.get_env(:guides, :ai_provider, Guides.AI.DisabledProvider)
    result = call_provider(provider, request)

    outcome =
      with {:ok, data, usage} <- result,
           {:ok, valid} <- Guides.AI.Validator.validate(request.operation, data, request.context) do
        {:ok, valid, usage}
      end

    diagnostics =
      case {outcome, result} do
        {{:error, :invalid_output}, {:ok, data, usage}} ->
          Map.put(usage, "validation", %{
            "operation" => request.operation,
            "requirement_checks" =>
              Enum.map(List.wrap(data["requirements"]), fn r ->
                if is_map(r),
                  do: %{
                    "valid" => Guides.Goals.valid_requirement?(r),
                    "catalogue_id_valid" =>
                      is_nil(r["skill_id"]) or not is_nil(Guides.Skills.get(r["skill_id"])),
                    "minutes_valid" => is_integer(r["minutes"]) and r["minutes"] in 1..600
                  },
                  else: %{"valid" => false}
              end)
          })

        _ ->
          %{}
      end

    {attrs, return} =
      case outcome do
        {:ok, valid, usage} ->
          {[status: "ready", result: valid, usage: usage, error_category: nil], :ok}

        {:error, category} ->
          retry? =
            attempt < 2 and category in [:timeout, :rate_limit, :unavailable, :invalid_output]

          status = if retry?, do: "queued", else: "failed"

          {[status: status, error_category: Atom.to_string(category), usage: diagnostics],
           if(retry?, do: {:error, category}, else: :ok)}
      end

    request |> change(attrs) |> Repo.update!()

    Phoenix.PubSub.broadcast(
      Guides.PubSub,
      "agent:#{request.user_id}",
      {:agent_request_updated, request.id}
    )

    return
  end
end
