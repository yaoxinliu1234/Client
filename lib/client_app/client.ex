defmodule ClientApp.Client do
  alias ClientApp.ClientStore
  @topic "client_status"

  defstruct [:token, :capacity, :status]

  def new(capacity) when is_integer(capacity) and capacity > 0 do
    token = generate_token()
    ClientStore.register_client(token, capacity)
  end

  def broadcast_status(token, status) when status in [:ready, :not_ready] do
    case ClientStore.update_status(token, status) do
      {:ok, client} ->
        Phoenix.PubSub.broadcast(ClientApp.PubSub, @topic, {:status_update, client})
        {:ok, client}
      error ->
        error
    end
  end

  def get_client(token) do
    ClientStore.get_client(token)
  end

  def list_clients do
    ClientStore.list_clients()
  end

  def subscribe do
    Phoenix.PubSub.subscribe(ClientApp.PubSub, @topic)
  end

  def unsubscribe do
    Phoenix.PubSub.unsubscribe(ClientApp.PubSub, @topic)
  end

  defp generate_token do
    :crypto.strong_rand_bytes(16)
    |> Base.url_encode64(padding: false)
  end
end
