defmodule ClientAppWeb.WelcomeLive do
  use ClientAppWeb, :live_view
  require Logger

  def mount(params, _session, socket) do
    name = params["name"] || generate_random_name() # Fallback to random name if not provided
    Logger.info("Welcome page mounted with name: #{name}")

    socket = socket
    |> assign(:name, name)

    {:ok, socket}
  end

  defp generate_random_name do
    first_names = ["Alice", "Bob", "Charlie", "David", "Eve", "Frank", "Grace", "Henry", "Ivy", "Jack"]
    last_names = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Martinez"]
    
    first_name = Enum.random(first_names)
    last_name = Enum.random(last_names)
    
    "#{first_name} #{last_name}"
  end

  def render(assigns) do
    ~H"""
    <div class="container mx-auto px-4 py-8 max-w-2xl">
      <div class="bg-white rounded-lg shadow-lg p-8">
        <h1 class="text-4xl font-bold text-center mb-8">Welcome to the Booking Page!</h1>
        
        <div class="mb-8">
          <p class="text-xl text-gray-700 mb-4">Hello, <%= @name %>!</p>
        </div>

        <div class="flex justify-center">
          <button 
            class="px-6 py-3 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors duration-200"
          >
            Proceed to Ticket Purchase
          </button>
        </div>
      </div>
    </div>
    """
  end
end 