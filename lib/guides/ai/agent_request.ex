defmodule Guides.AI.AgentRequest do
  use Ecto.Schema
  import Ecto.Changeset
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "agent_requests" do
    belongs_to :user, Guides.Accounts.User
    field :operation, :string
    field :context, :map
    field :idempotency_key, :string
    field :status, :string, default: "queued"
    field :attempts, :integer, default: 0
    field :result, :map
    field :error_category, :string
    field :usage, :map, default: %{}
    field :model, :string
    field :prompt_version, :string, default: "5"
    timestamps(type: :utc_datetime)
  end

  def changeset(request, attrs) do
    request
    |> cast(attrs, [:operation, :context, :idempotency_key, :model])
    |> validate_required([:operation, :context, :idempotency_key])
    |> validate_inclusion(:operation, ["discover_skills", "plan_path", "lesson"])
    |> validate_length(:idempotency_key, min: 1, max: 100)
    |> unique_constraint([:user_id, :idempotency_key])
  end
end
