defmodule Guides.Repo.Migrations.AddGoals do
  use Ecto.Migration

  def change do
    drop unique_index(:learning_paths, [:user_id])

    alter table(:learning_paths) do
      add :selected, :boolean, null: false, default: false
    end

    execute "UPDATE learning_paths SET selected = true", "SELECT 1"

    create unique_index(:learning_paths, [:user_id],
             where: "selected = true",
             name: :learning_paths_selected_user_index
           )

    create table(:learning_goals, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :kind, :string, null: false
      add :title, :text, null: false
      add :requirements, {:array, :map}, default: [], null: false
      add :version, :integer, default: 1, null: false
      add :path_id, references(:learning_paths, type: :binary_id, on_delete: :nilify_all)
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:learning_goals, [:user_id])
  end
end
