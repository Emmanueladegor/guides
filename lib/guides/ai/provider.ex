defmodule Guides.AI.Provider do
  @callback generate(String.t(), map(), keyword()) :: {:ok, map(), map()} | {:error, atom()}
end
