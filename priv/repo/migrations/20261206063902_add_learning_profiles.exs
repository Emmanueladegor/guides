defmodule Guides.Repo.Migrations.AddLearningProfiles do
  use Ecto.Migration

  def change do
    create table(:learning_profiles, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :skills, {:array, :map}, default: [], null: false
      add :experience, :text, default: ""
      add :goal, :text, default: ""
      add :version, :integer, default: 1, null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:learning_profiles, [:user_id])
  end
end
