defmodule ClientApp.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ClientAppWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:client_app, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: ClientApp.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: ClientApp.Finch},
      {ClientApp.StatusStore, []},
      # Start a worker by calling: ClientApp.Worker.start_link(arg)
      # {ClientApp.Worker, arg},
      # Start to serve requests, typically the last entry
      ClientAppWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ClientApp.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ClientAppWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
