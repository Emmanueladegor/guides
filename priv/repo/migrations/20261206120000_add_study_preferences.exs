defmodule Guides.Repo.Migrations.AddStudyPreferences do
  use Ecto.Migration

  def change do
    create table(:study_preferences, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :session_minutes, :integer, null: false
      add :days_per_week, :integer, null: false
      add :version, :integer, null: false, default: 1
      timestamps(type: :utc_datetime)
    end

    create unique_index(:study_preferences, [:user_id])

    create constraint(:study_preferences, :valid_study_pace,
             check: "session_minutes BETWEEN 5 AND 180 AND days_per_week BETWEEN 1 AND 7"
           )
  end
end
