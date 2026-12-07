defmodule Guides.AI do
  @moduledoc "Durable, account-scoped generation requests. Model output never commits learning state."
  import Ecto.Query
  alias Guides.{Repo, Accounts.Scope}
  alias Guides.AI.{AgentRequest, GenerateWorker}

  def request(%Scope{user: user}, operation, %{"text" => text} = context, key)
      when is_binary(text) and byte_size(text) <= 20_000 and is_binary(key) do
    Repo.transaction(fn ->
      Repo.one!(from u in Guides.Accounts.User, where: u.id == ^user.id, lock: "FOR UPDATE")
      existing = Repo.get_by(AgentRequest, user_id: user.id, idempotency_key: key)

      cond do
        existing && existing.operation == operation && existing.context == context ->
          existing

        existing ->
          Repo.rollback(:idempotency_conflict)

        Repo.exists?(
          from r in AgentRequest,
            where: r.user_id == ^user.id and r.status in ["queued", "running"]
        ) ->
          Repo.rollback(:busy)

        true ->
          changeset =
            AgentRequest.changeset(%AgentRequest{user_id: user.id}, %{
              operation: operation,
              context: Map.take(context, ["text"]),
              idempotency_key: key,
              model: Application.get_env(:guides, :llm_model)
            })

          case Repo.insert(changeset) do
            {:ok, request} ->
              %{request_id: request.id} |> GenerateWorker.new() |> Oban.insert!()
              request

            {:error, changeset} ->
              Repo.rollback(changeset)
          end
      end
    end)
  end

  def request(_, _, _, _), do: {:error, :invalid_input}

  def get_request(%Scope{user: user}, id) do
    with {:ok, uuid} <- Ecto.UUID.cast(id),
         %AgentRequest{} = request <- Repo.get_by(AgentRequest, id: uuid, user_id: user.id) do
      {:ok, request}
    else
      _ -> {:error, :not_found}
    end
  end

  def list_requests(%Scope{user: user}) do
    Repo.all(
      from r in AgentRequest,
        where: r.user_id == ^user.id,
        order_by: [desc: r.inserted_at, desc: r.id],
        limit: 50
    )
    |> Enum.reverse()
  end

  def enabled?,
    do:
      Application.get_env(:guides, :ai_provider, Guides.AI.DisabledProvider) !=
        Guides.AI.DisabledProvider

  def latest(%Scope{user: user}, operation, context) do
    Repo.one(
      from r in AgentRequest,
        where: r.user_id == ^user.id and r.operation == ^operation and r.context == ^context,
        order_by: [desc: r.inserted_at, desc: r.id],
        limit: 1
    )
  end

  def generate_cached(scope, operation, context) do
    case latest(scope, operation, context) do
      %{status: "ready", prompt_version: version}
      when operation == "discover_skills" and version != "3" ->
        request(scope, operation, context, Ecto.UUID.generate())

      %{status: status} = request when status in ["ready", "queued", "running"] ->
        {:ok, request}

      _ ->
        request(scope, operation, context, Ecto.UUID.generate())
    end
  end

  def subscribe(%Scope{user: user}),
    do: Phoenix.PubSub.subscribe(Guides.PubSub, "agent:#{user.id}")
end
