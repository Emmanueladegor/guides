defmodule Guides.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      GuidesWeb.Telemetry,
      Guides.Repo,
      {Oban, Application.fetch_env!(:guides, Oban)},
      {DNSCluster, query: Application.get_env(:guides, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Guides.PubSub},
      # Start a worker by calling: Guides.Worker.start_link(arg)
      # {Guides.Worker, arg},
      # Start to serve requests, typically the last entry
      GuidesWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Guides.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    GuidesWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
