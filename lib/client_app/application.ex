defmodule ClientApp.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Start the Telemetry supervisor
      ClientAppWeb.Telemetry,
      # Start the ETS-based storage
      ClientApp.ClientStorage,
      # Start the Redis PubSub
      ClientApp.RedisPubSub,
      # Start the PubSub system
      Supervisor.child_spec({Phoenix.PubSub, name: ClientApp.PubSub}, id: :client_app_pubsub),
      # Start the Endpoint (http/https)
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
