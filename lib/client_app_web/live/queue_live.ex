defmodule ClientAppWeb.QueueLive do
  use ClientAppWeb, :live_view
  require Logger
  alias ClientApp.ClientStorage

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket) do
      # Subscribe to PubSub system
      Phoenix.PubSub.subscribe(ClientApp.PubSub, "queue_status")
      Logger.info("Subscribed to queue_status topic")
    end

    # Get or generate client ID from session
    client_id = session["client_id"] || "client_#{:rand.uniform(1000)}"
    Logger.info("Client ID: #{client_id}")

    # Get initial status from storage
    status = case ClientStorage.get_status(client_id) do
      {:ok, status} -> status
      {:error, :not_found} -> %{ready: false, capacity: 1, in_queue: false, position: nil}
    end

    {:ok, assign(socket,
      ready: status.ready,
      capacity: status.capacity,
      client_id: client_id,
      in_queue: status.in_queue,
      position: status.position || 0
    )}
  end

  @impl true
  def handle_event("join_queue", _params, socket) do
    Logger.info("Join Queue clicked for client: #{socket.assigns.client_id}")
    # Here you would implement the queue position logic
    position = 1  # This should come from your queue management system
    ClientStorage.store_status(socket.assigns.client_id, false, 1, true, position)

    # Broadcast queue position update
    Phoenix.PubSub.broadcast(
      ClientApp.PubSub,
      "queue_status",
      %{
        event: "queue_update",
        payload: %{
          client_id: socket.assigns.client_id,
          position: position,
          in_queue: true
        }
      }
    )

    {:noreply, assign(socket, in_queue: true, position: position)}
  end

  @impl true
  def handle_event("mark_ready", _params, socket) do
    Logger.info("Mark as Ready clicked for client: #{socket.assigns.client_id}")
    ClientStorage.store_status(socket.assigns.client_id, true, 1, true, socket.assigns.position)

    # Broadcast ready status
    Phoenix.PubSub.broadcast(
      ClientApp.PubSub,
      "queue_status",
      %{
        event: "client_ready",
        payload: %{
          client_id: socket.assigns.client_id,
          ready: true,
          capacity: 1,
          position: socket.assigns.position
        }
      }
    )

    # Redirect to ticket buying page
    {:noreply, push_navigate(socket, to: "/tickets")}
  end

  @impl true
  def handle_event("mark_not_ready", _params, socket) do
    Logger.info("Mark as Not Ready clicked for client: #{socket.assigns.client_id}")
    ClientStorage.store_status(socket.assigns.client_id, false, 0, true, socket.assigns.position)

    # Broadcast not ready status
    Phoenix.PubSub.broadcast(
      ClientApp.PubSub,
      "queue_status",
      %{
        event: "client_ready",
        payload: %{
          client_id: socket.assigns.client_id,
          ready: false,
          capacity: 0,
          position: socket.assigns.position
        }
      }
    )

    {:noreply, assign(socket, ready: false, capacity: 1)}
  end

  @impl true
  def handle_info(%{"event" => "client_ready", "payload" => %{"client_id" => client_id, "ready" => ready, "capacity" => capacity, "position" => position}}, socket) do
    Logger.info("Received queue status update for client #{client_id}: ready=#{ready}, capacity=#{capacity}, position=#{position}")

    # Only update if this is the current client
    if client_id == socket.assigns.client_id do
      {:noreply, assign(socket, ready: ready, capacity: capacity, position: position)}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info(%{"event" => "queue_update", "payload" => %{"client_id" => client_id, "position" => position, "in_queue" => in_queue}}, socket) do
    Logger.info("Received queue position update for client #{client_id}: position=#{position}, in_queue=#{in_queue}")

    # Only update if this is the current client
    if client_id == socket.assigns.client_id do
      {:noreply, assign(socket, position: position, in_queue: in_queue)}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info(msg, socket) do
    Logger.info("Unhandled message in QueueLive: #{inspect(msg)}")
    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="container mx-auto p-4">
      <div class="bg-white rounded-lg shadow p-6">
        <h2 class="text-2xl font-bold mb-4">Queue Status</h2>

        <%= if !@in_queue do %>
          <div class="mb-4">
            <p class="text-lg">You are not in the queue yet.</p>
          </div>
          <div class="flex items-center space-x-4">
            <button
              phx-click="join_queue"
              class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-green-600 hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500"
            >
              Join Queue
            </button>
          </div>
        <% else %>
          <div class="mb-4">
            <p class="text-lg">Your position in queue: #<%= @position %></p>
            <%= if @position == 1 do %>
              <p class="text-lg mt-2">It's your turn! Please mark as ready to proceed to ticket purchase.</p>
            <% end %>
          </div>
          <%= if @position == 1 do %>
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
          <% end %>
        <% end %>
      </div>
    </div>
    """
  end
end
