defmodule ClientAppWeb.ClientLive do
  use ClientAppWeb, :live_view
  require Logger

  def mount(_params, _session, socket) do
    {:ok, assign(socket, ready: false, capacity: 1)}
  end

  def handle_event("mark_ready", %{"capacity" => capacity}, socket) do
    send_ready_status(socket, capacity)
  end

  defp send_ready_status(socket, capacity) do
    client_id = "client_#{socket.id}"
    message = Jason.encode!(%{
      client_id: client_id,
      capacity: String.to_integer(capacity),
      ready: true
    })

    case Redix.pipeline(ClientApp.Redis, [
      ["PUBLISH", "client_status", message]
    ]) do
      {:ok, [_subscribers]} ->
        Logger.info("✅ Successfully sent ready status to Redis")
        Logger.info("Message: #{message}")
        {:noreply, push_navigate(socket, to: "/waiting")}
      {:error, error} ->
        Logger.error("❌ Failed to send ready status: #{inspect(error)}")
        {:noreply, socket}
    end
  end
end
