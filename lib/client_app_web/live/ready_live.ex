defmodule ClientAppWeb.ReadyLive do
  use ClientAppWeb, :live_view
  require Logger
  alias ClientApp.ClientNotifier
  alias ClientApp.ClientStorage

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket) do
      # Subscribe to PubSub system
      Phoenix.PubSub.subscribe(ClientApp.PubSub, "client_status")
      Logger.info("Subscribed to client_status topic")
    end

    # Get or generate client ID from session
    client_id = session["client_id"] || "client_#{:rand.uniform(1000)}"
    Logger.info("Client ID: #{client_id}")

    # Get initial status from storage
    status = case ClientStorage.get_status(client_id) do
      {:ok, status} -> status
      {:error, :not_found} -> %{ready: false, capacity: 1}
    end

    {:ok, assign(socket,
      ready: status.ready,
      capacity: status.capacity,
      client_id: client_id
    )}
  end

  @impl true
  def handle_event("mark_ready", _params, socket) do
    Logger.info("Mark as Ready clicked for client: #{socket.assigns.client_id}")
    ClientStorage.store_status(socket.assigns.client_id, true, 1, true, 1)

    # Broadcast to both topics
    payload = %{
      client_id: socket.assigns.client_id,
      ready: true,
      capacity: 1,
      position: 1
    }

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
    ClientStorage.store_status(socket.assigns.client_id, false, 0, true, 1)

    # Broadcast to both topics
    payload = %{
      client_id: socket.assigns.client_id,
      ready: false,
      capacity: 0,
      position: 1
    }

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

    {:noreply, assign(socket, ready: false, capacity: 1)}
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
    <div class="container mx-auto p-4">
      <div class="bg-white rounded-lg shadow p-6">
        <h2 class="text-2xl font-bold mb-4">Client Status</h2>

        <div class="mb-4">
          <p class="text-lg">Status: <%= if @ready, do: "Ready", else: "Not Ready" %></p>
        </div>

        <div class="flex items-center space-x-4">
          <%= if !@ready do %>
            <button
              phx-click="mark_ready"
              class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
            >
              Mark as Ready
            </button>
          <% else %>
            <button
              phx-click="mark_not_ready"
              class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-red-600 hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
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
