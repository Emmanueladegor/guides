defmodule Guides.Repo.Migrations.AddAiTestingBudget do
  use Ecto.Migration

  def change do
    create table(:ai_testing_budget, primary_key: false) do
      add :id, :integer, primary_key: true
      add :reserved_cents, :integer, null: false, default: 0
    end

    create constraint(:ai_testing_budget, :bounded_testing_budget,
             check: "id = 1 AND reserved_cents BETWEEN 0 AND 500"
           )

    execute "INSERT INTO ai_testing_budget (id, reserved_cents) VALUES (1, 0)",
            "DELETE FROM ai_testing_budget WHERE id = 1"
  end
end
