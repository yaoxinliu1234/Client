defmodule ClientAppWeb.WaitingLive do
  use ClientAppWeb, :live_view
  require Logger

  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(ClientApp.PubSub, "client_status")
      {:ok, assign(socket, clients: [])}
    else
      {:ok, assign(socket, clients: [])}
    end
  end

  def handle_info({:status_update, %{status: status, token: token, capacity: _capacity} = client}, socket) do
    Logger.info("Received status update for client: #{token} with status: #{status}")
    {:noreply, update(socket, :clients, &[client | &1])}
  end

  def terminate(_reason, _socket) do
    :ok
  end
end
