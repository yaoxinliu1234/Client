defmodule ClientAppWeb.WaitingLive do
  use ClientAppWeb, :live_view
  require Logger

  def mount(_params, _session, socket) do
    if connected?(socket) do
      # Subscribe to Redis for updates using Redix.PubSub
      {:ok, conn} = Redix.PubSub.start_link("redis://localhost:6379")
      {:ok, _} = Redix.PubSub.subscribe(conn, "client_status", self())
      {:ok, assign(socket, redis_conn: conn)}
    else
      {:ok, socket}
    end
  end

  def handle_info({:redix_pubsub, _conn, _ref, :message, %{channel: "client_status", payload: message}}, socket) do
    case Jason.decode(message) do
      {:ok, %{"client_id" => client_id, "capacity" => capacity, "ready" => true}} ->
        Logger.info("Received ready status for client: #{client_id} with capacity: #{capacity}")
        {:noreply, socket}
      {:error, error} ->
        Logger.error("Failed to decode message: #{inspect(error)}")
        {:noreply, socket}
    end
  end

  def handle_info({:redix_pubsub, _conn, _ref, :subscribed, %{channel: channel}}, socket) do
    Logger.info("Subscribed to #{channel}")
    {:noreply, socket}
  end

  def handle_info({:redix_pubsub, _conn, _ref, :unsubscribed, %{channel: channel}}, socket) do
    Logger.info("Unsubscribed from #{channel}")
    {:noreply, socket}
  end

  def terminate(_reason, socket) do
    if socket.assigns[:redis_conn] do
      Redix.PubSub.stop(socket.assigns.redis_conn)
    end
    :ok
  end
end
