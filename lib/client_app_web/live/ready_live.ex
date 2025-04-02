defmodule ClientAppWeb.ReadyLive do
  use ClientAppWeb, :live_view
  require Logger
  alias ClientApp.ClientNotifier
  alias ClientApp.ClientStorage
  alias ClientApp.QueueClient

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket) do
      # Subscribe to both PubSub topics
      Phoenix.PubSub.subscribe(ClientApp.PubSub, "client_status")
      Phoenix.PubSub.subscribe(ClientApp.PubSub, "queue_status")
      Logger.info("Subscribed to client_status and queue_status topics")
    end

    # Get or generate client ID from session
    client_id = session["client_id"] || "client_#{:rand.uniform(1000)}"
    Logger.info("Client ID: #{client_id}")

    # Get initial status from storage
    status = case ClientStorage.get_status(client_id) do
      {:ok, status} -> status
      {:error, :not_found} -> %{ready: false, capacity: 1}
    end

    socket = socket
    |> assign(:ready, status.ready)
    |> assign(:capacity, status.capacity)
    |> assign(:client_id, client_id)
    |> assign(:socket_id, socket.id)

    {:ok, socket}
  end

  @impl true
  def handle_event("mark_ready", _params, socket) do
    Logger.info("Mark as Ready clicked for client: #{socket.assigns.client_id}")

    # Store the status in ETS
    ClientStorage.store_status(socket.assigns.client_id, true, 1, true, 1)

    # Prepare the payload with all necessary information
    payload = %{
      client_id: socket.assigns.client_id,
      ready: true,
      capacity: 1,
      socket_id: socket.id
    }

    # Log the client ready status
    Logger.info("✅ Client ready status received from Redis:")
    Logger.info("Client ID: #{payload.client_id}")
    Logger.info("Ready: #{payload.ready}")
    Logger.info("Capacity: #{payload.capacity}")
    Logger.info("Socket ID: #{payload.socket_id}")

    # Send message to queue server
    Task.start(fn ->
      case QueueClient.notify_status_change(payload.client_id, true, payload.capacity) do
        :ok ->
          Logger.info("✅ Successfully notified queue server")
        {:error, reason} ->
          Logger.error("❌ Failed to notify queue server: #{inspect(reason)}")
      end
    end)

    # Broadcast to client_status topic
    Phoenix.PubSub.broadcast(
      ClientApp.PubSub,
      "client_status",
      %{
        event: "client_ready",
        payload: payload
      }
    )

    # Broadcast to queue_status topic
    Phoenix.PubSub.broadcast(
      ClientApp.PubSub,
      "queue_status",
      %{
        event: "client_ready",
        payload: payload
      }
    )

    {:noreply, assign(socket, ready: true, capacity: 1)}
  end

  @impl true
  def handle_event("mark_not_ready", _params, socket) do
    Logger.info("Mark as Not Ready clicked for client: #{socket.assigns.client_id}")

    # Store the status in ETS
    ClientStorage.store_status(socket.assigns.client_id, false, 0, true, 1)

    # Prepare the payload with all necessary information
    payload = %{
      client_id: socket.assigns.client_id,
      ready: false,
      capacity: 0,
      socket_id: socket.id
    }

    # Log the client not ready status
    Logger.info("Client not ready status:")
    Logger.info("Client ID: #{payload.client_id}")
    Logger.info("Ready: #{payload.ready}")
    Logger.info("Capacity: #{payload.capacity}")
    Logger.info("Socket ID: #{payload.socket_id}")

    # Send message to queue server
    Task.start(fn ->
      case QueueClient.notify_status_change(payload.client_id, false, payload.capacity) do
        :ok ->
          Logger.info("✅ Successfully notified queue server")
        {:error, reason} ->
          Logger.error("❌ Failed to notify queue server: #{inspect(reason)}")
      end
    end)

    # Broadcast to client_status topic
    Phoenix.PubSub.broadcast(
      ClientApp.PubSub,
      "client_status",
      %{
        event: "client_ready",
        payload: payload
      }
    )

    # Broadcast to queue_status topic
    Phoenix.PubSub.broadcast(
      ClientApp.PubSub,
      "queue_status",
      %{
        event: "client_ready",
        payload: payload
      }
    )

    {:noreply, assign(socket, ready: false, capacity: 0)}
  end

  @impl true
  def handle_info(%{"event" => "client_ready", "payload" => %{"ready" => ready, "capacity" => capacity}}, socket) do
    Logger.info("Received Redis client status update: #{inspect(%{ready: ready, capacity: capacity})}")
    {:noreply, assign(socket, ready: ready, capacity: capacity)}
  end

  @impl true
  def handle_info(msg, socket) do
    Logger.info("Unhandled message in ReadyLive: #{inspect(msg)}")
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="container mx-auto px-4 py-8 max-w-2xl">
      <h1 class="text-4xl font-bold text-center mb-12">Client Page</h1>

      <div class="bg-white rounded-lg shadow-lg p-8">
        <div class="mb-8">
          <h2 class="text-2xl text-gray-700 mb-4">Current Status:</h2>
          <div class="flex items-center">
            <span class={[
              "px-6 py-2 rounded-full text-lg font-medium",
              @ready && "bg-green-100 text-green-800",
              !@ready && "bg-red-100 text-red-800"
            ]}>
              <%= if @ready, do: "Ready", else: "Not ready" %>
            </span>
          </div>
        </div>

        <div>
          <%= if !@ready do %>
            <button
              phx-click="mark_ready"
              class="w-full py-4 px-6 bg-[#4B75F3] hover:bg-[#3d61d9] text-white text-lg font-medium rounded-lg transition-colors duration-200"
            >
              Mark as Ready
            </button>
          <% else %>
            <button
              phx-click="mark_not_ready"
              class="w-full py-4 px-6 bg-red-500 hover:bg-red-600 text-white text-lg font-medium rounded-lg transition-colors duration-200"
            >
              Mark as Not Ready
            </button>
          <% end %>
        </div>
      </div>
    </div>
    """
  end
end
