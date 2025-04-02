defmodule ClientAppWeb.ClientLive do
  use ClientAppWeb, :live_view
  alias ClientApp.{Client, QueueClient}
  require Logger

  def mount(_params, _session, socket) do
    if connected?(socket) do
      Client.subscribe()
    end

    {:ok, assign(socket,
      ready: false,
      capacity: 10,
      client: nil,
      status_updates: []
    )}
  end

  def handle_event("mark_ready", %{"capacity" => capacity}, socket) do
    {capacity, _} = Integer.parse(capacity)
    client = Client.new(capacity)
    {:ok, updated_client} = Client.broadcast_status(client.token, :ready)

    # Notify queue application
    Task.start(fn ->
      QueueClient.notify_status_change(client.token, :ready, capacity)
    end)

    {:noreply, assign(socket, client: updated_client, ready: true)}
  end

  def handle_event("toggle_status", _, socket) do
    %{client: client} = socket.assigns
    new_status = if client.status == :ready, do: :not_ready, else: :ready
    {:ok, updated_client} = Client.broadcast_status(client.token, new_status)

    # Notify queue application
    Task.start(fn ->
      QueueClient.notify_status_change(client.token, new_status, client.capacity)
    end)

    {:noreply, assign(socket, client: updated_client, ready: updated_client.status == :ready)}
  end

  def handle_info({:status_update, message}, socket) do
    updates = [message | socket.assigns.status_updates] |> Enum.take(10)
    {:noreply, assign(socket, status_updates: updates)}
  end

  defp status_color(:ready), do: "text-green-600"
  defp status_color(:not_ready), do: "text-yellow-600"
end
