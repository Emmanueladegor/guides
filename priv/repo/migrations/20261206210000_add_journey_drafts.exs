defmodule Guides.Repo.Migrations.AddJourneyDrafts do
  use Ecto.Migration

  def change do
    create table(:journey_drafts, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :data, :map, null: false, default: %{}
      add :stage, :integer, null: false, default: 0
      add :version, :integer, null: false, default: 1
      add :path_id, references(:learning_paths, type: :binary_id, on_delete: :nilify_all)
      timestamps(type: :utc_datetime)
    end

    create unique_index(:journey_drafts, [:user_id])
  end
end
