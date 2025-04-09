defmodule ClientApp.Client do
  alias ClientApp.ClientStore
  @topic "client_status"

  defstruct [:token, :capacity, :status, :tokens, :timestamp]

  def new(capacity) when is_integer(capacity) and capacity > 0 do
    # Generate primary token and additional tokens for capacity
    primary_token = generate_token()
    additional_tokens = Enum.map(1..capacity, fn _i -> generate_token() end)
    
    # Create client with all tokens
    client = %{
      token: primary_token,
      capacity: capacity,
      status: :not_ready,
      tokens: additional_tokens,
      timestamp: DateTime.utc_now()
    }
    
    # Register in store
    ClientStore.register_client(primary_token, client)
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
