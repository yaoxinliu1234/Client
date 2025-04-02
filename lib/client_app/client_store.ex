defmodule ClientApp.ClientStore do
  use GenServer

  @table_name :client_store

  # Client API
  def start_link(_) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  def register_client(token, capacity) do
    client = %{
      token: token,
      capacity: capacity,
      status: :not_ready,
      timestamp: DateTime.utc_now()
    }
    GenServer.call(__MODULE__, {:register_client, token, client})
  end

  def update_status(token, status) when status in [:ready, :not_ready] do
    GenServer.call(__MODULE__, {:update_status, token, status})
  end

  def get_client(token) do
    GenServer.call(__MODULE__, {:get_client, token})
  end

  def list_clients do
    GenServer.call(__MODULE__, :list_clients)
  end

  # Server Callbacks
  @impl true
  def init(_) do
    table = :ets.new(@table_name, [:set, :public, :named_table, :protected])
    {:ok, table}
  end

  @impl true
  def handle_call({:register_client, token, client}, _from, table) do
    :ets.insert(table, {token, client})
    {:reply, client, table}
  end

  @impl true
  def handle_call({:update_status, token, status}, _from, table) do
    case :ets.lookup(table, token) do
      [{^token, client}] ->
        updated_client = %{client | status: status, timestamp: DateTime.utc_now()}
        :ets.insert(table, {token, updated_client})
        {:reply, {:ok, updated_client}, table}
      [] ->
        {:reply, {:error, :not_found}, table}
    end
  end

  @impl true
  def handle_call({:get_client, token}, _from, table) do
    reply = case :ets.lookup(table, token) do
      [{^token, client}] -> {:ok, client}
      [] -> {:error, :not_found}
    end
    {:reply, reply, table}
  end

  @impl true
  def handle_call(:list_clients, _from, table) do
    clients = :ets.tab2list(table)
    |> Enum.map(fn {_token, client} -> client end)
    {:reply, clients, table}
  end
end
