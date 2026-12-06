defmodule Guides.Repo.Migrations.AddClassroomRecords do
  use Ecto.Migration

  def change do
    create table(:learning_lessons, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false

      add :path_id, references(:learning_paths, type: :binary_id, on_delete: :delete_all),
        null: false

      add :step_key, :string, null: false
      add :fingerprint, :string, null: false
      add :content, :map, null: false
      add :quiz_key, :map, null: false
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:learning_lessons, [:path_id, :step_key, :fingerprint])

    create table(:learning_entries, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false

      add :path_id, references(:learning_paths, type: :binary_id, on_delete: :delete_all),
        null: false

      add :lesson_id, references(:learning_lessons, type: :binary_id, on_delete: :delete_all),
        null: false

      add :kind, :string, null: false
      add :text, :text
      add :answers, :map
      add :score, :integer
      add :total, :integer
      add :client_id, :string, null: false
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:learning_entries, [:user_id, :lesson_id, :kind, :client_id])
    create index(:learning_entries, [:user_id, :path_id])
  end
end
