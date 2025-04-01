defmodule ClientAppWeb.TicketBuyingLive do
  use ClientAppWeb, :live_view
  require Logger

  def mount(params, _session, socket) do
    client_id = params["client_id"]
    Logger.info("Ticket buying page mounted for client: #{client_id}")

    socket = socket
    |> assign(:client_id, client_id)
    |> assign(:selected_ticket, nil)
    |> assign(:quantity, 1)

    {:ok, socket}
  end

  def handle_event("select_ticket", %{"ticket" => ticket}, socket) do
    socket = assign(socket, :selected_ticket, ticket)
    {:noreply, socket}
  end

  def handle_event("update_quantity", %{"quantity" => quantity}, socket) do
    quantity = String.to_integer(quantity)
    socket = assign(socket, :quantity, quantity)
    {:noreply, socket}
  end

  def handle_event("purchase", _, socket) do
    # Here you would handle the actual purchase logic
    socket = put_flash(socket, :info, "Purchase successful!")
    {:noreply, socket}
  end
end
