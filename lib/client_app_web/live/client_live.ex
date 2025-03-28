defmodule ClientAppWeb.ClientLive do
  use ClientAppWeb, :live_view
  require Logger

  def mount(_params, _session, socket) do
    socket = socket
    |> assign(:ready, false)
    |> assign(:capacity, 1)

    {:ok, socket}
  end

  def handle_event("mark_ready", %{"capacity" => capacity}, socket) do
    capacity = String.to_integer(capacity)

    # Send ready status through Redis
    case send_ready_status("client_#{socket.id}", capacity) do
      {:ok, _} ->
        socket = socket
        |> assign(:ready, true)
        |> put_flash(:info, "Marked as ready with capacity #{capacity}")
        {:noreply, socket}
      {:error, error} ->
        socket = put_flash(socket, :error, "Failed to mark as ready: #{inspect(error)}")
        {:noreply, socket}
    end
  end

  defp send_ready_status(client_id, capacity) do
    # Connect to Redis
    {:ok, conn} = Redix.start_link("redis://localhost:6379")

    # Prepare the message
    message = Jason.encode!(%{
      client_id: client_id,
      ready: true,
      capacity: capacity
    })

    # Send the message to Redis
    case Redix.command(conn, ["PUBLISH", "client_status", message]) do
      {:ok, 1} ->
        Logger.info("✅ Successfully sent ready status to Redis")
        Logger.info("Message: #{message}")
        Redix.stop(conn)
        {:ok, "Message sent"}
      {:ok, 0} ->
        Logger.warn("⚠️ Message sent but no subscribers received it")
        Redix.stop(conn)
        {:error, "No subscribers"}
      {:error, error} ->
        Logger.error("❌ Error sending message: #{inspect(error)}")
        Redix.stop(conn)
        {:error, error}
    end
  end
end
