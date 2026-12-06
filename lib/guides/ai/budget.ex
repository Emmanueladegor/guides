defmodule Guides.AI.Budget do
  @moduledoc "Global testing allowance. Reserve conservatively before each paid attempt; never refund uncertain calls."
  alias Guides.Repo

  # $5 total, shared across every account and worker using this database.
  # At most 100 attempts at $0.05 reserved each. The provider restricts model,
  # request size and output tokens so this exceeds its estimated maximum cost.
  def reserve do
    case Ecto.Adapters.SQL.query(
           Repo,
           "UPDATE ai_testing_budget SET reserved_cents = reserved_cents + 5 WHERE id = 1 AND reserved_cents + 5 <= 500 RETURNING reserved_cents",
           []
         ) do
      {:ok, %{num_rows: 1}} -> :ok
      {:ok, _} -> {:error, :budget_exhausted}
      {:error, _} -> {:error, :budget_unavailable}
    end
  end
end
