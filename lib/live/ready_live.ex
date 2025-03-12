defmodule ClientAppWeb.ReadyLive do
  use ClientAppWeb, :live_view

  def mount(_params, _session, socket) do
    # Ensure the status Agent exists
    ClientApp.StatusStore.ensure_exists()

    # Get the stored status (default to "Not Ready" if missing)
    status = ClientApp.StatusStore.get_status()

    {:ok, assign(socket, status: status)}
  end

  def handle_event("mark_ready", %{"capacity" => capacity}, socket) do
    # Update the status in the Agent
    ClientApp.StatusStore.set_status("Ready")

    # Prepare the data to send (status and capacity)
    ready = true

    # Send the readiness status and capacity to the queue app
    ClientApp.ClientNotifier.mark_as_ready(ready, capacity)

    # Update the socket with the new status
    {:noreply, assign(socket, status: "Ready")}
  end

  def render(assigns) do
    ~H"""
    <div class="flex flex-col items-center justify-center min-h-screen bg-gray-100">
      <div class="bg-white shadow-lg rounded-lg p-12 max-w-lg text-center">
        <h2 class="text-4xl font-extrabold text-gray-900 mb-6">Client Ready System</h2>

        <p class="text-2xl text-gray-700 mb-6">Status: <%= @status %></p>

        <%= if @status == "Ready" do %>
          <div class="mt-6 flex items-center justify-center bg-green-100 px-6 py-3 rounded-lg shadow">
            <span class="text-green-700 text-xl font-bold">✅ You are ready!</span>
          </div>
        <% else %>
          <button phx-click="mark_ready" phx-value-capacity="10"
                  class="mt-6 bg-blue-600 text-green font-semibold px-6 py-3 rounded-lg shadow-md
                         hover:bg-blue-700 transition duration-300 ease-in-out">
            Mark as Ready
          </button>
        <% end %>
      </div>
    </div>
    """
  end
end
