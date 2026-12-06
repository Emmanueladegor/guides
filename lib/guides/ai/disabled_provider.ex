defmodule Guides.AI.DisabledProvider do
  @moduledoc "Explicit build-only mode. Never sends a network request."
  @behaviour Guides.AI.Provider
  @impl true
  def generate(_operation, _context, _opts), do: {:error, :disabled}
end
