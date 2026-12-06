defmodule Guides.Repo.Migrations.AddAgentRequestsAndOban do
  use Ecto.Migration

  def up do
    Oban.Migration.up()

    create table(:agent_requests, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :operation, :string, null: false
      add :context, :map, null: false
      add :idempotency_key, :string, null: false
      add :status, :string, null: false, default: "queued"
      add :attempts, :integer, null: false, default: 0
      add :result, :map
      add :error_category, :string
      add :usage, :map, default: %{}
      add :model, :string
      add :prompt_version, :string, null: false, default: "1"
      timestamps(type: :utc_datetime)
    end

    create unique_index(:agent_requests, [:user_id, :idempotency_key])
    create index(:agent_requests, [:user_id, :status])
  end

  def down do
    drop table(:agent_requests)
    Oban.Migration.down()
  end
end
