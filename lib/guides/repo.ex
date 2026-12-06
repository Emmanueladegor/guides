defmodule Guides.Repo do
  use Ecto.Repo,
    otp_app: :guides,
    adapter: Ecto.Adapters.Postgres
end
