defmodule Guides.Repo.Migrations.AddLearningPaths do
  use Ecto.Migration

  def change do
    create table(:learning_paths, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :title, :text, null: false
      add :goal, :text, null: false
      add :source, :string, null: false
      add :active_version, :integer
      add :revision, :integer, null: false, default: 0
      add :last_step_key, :string
      timestamps(type: :utc_datetime)
    end

    create unique_index(:learning_paths, [:user_id])

    create table(:path_versions, primary_key: false) do
      add :id, :binary_id, primary_key: true

      add :path_id, references(:learning_paths, type: :binary_id, on_delete: :delete_all),
        null: false

      add :number, :integer, null: false
      add :steps, {:array, :map}, null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:path_versions, [:path_id, :number])
  end
end
