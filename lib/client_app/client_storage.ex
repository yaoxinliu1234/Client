defmodule ClientApp.ClientStorage do
  use GenServer
  require Logger

  def start_link(_) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  @impl true
  def init(_) do
    :ets.new(:client_status, [:named_table, :public, :set])
    Logger.info("Client storage initialized")
    {:ok, %{}}
  end

  def store_status(client_id, ready, capacity, in_queue, position) do
    :ets.insert(:client_status, {client_id, %{ready: ready, capacity: capacity, in_queue: in_queue, position: position}})
    Logger.info("Stored client status: #{inspect(client_id)} - ready: #{ready}, capacity: #{capacity}, in_queue: #{in_queue}, position: #{position}")
    :ok
  end

  def get_status(client_id) do
    case :ets.lookup(:client_status, client_id) do
      [{^client_id, status}] -> {:ok, status}
      [] -> {:error, :not_found}
    end
  end

  def get_all_statuses do
    :ets.tab2list(:client_status)
    |> Enum.map(fn {id, status} -> %{id: id} |> Map.merge(status) end)
  end
end
