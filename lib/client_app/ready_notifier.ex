defmodule ClientApp.ClientNotifier do
  require Logger
  alias ClientApp.RedisPubSub

  def mark_as_ready(client_id, capacity) do
    # Store in ETS
    ClientApp.ClientStorage.store_status(client_id, true, capacity, true, 1)

    # Broadcast via Redis PubSub
    payload = %{
      topic: "client_status",
      event: "client_ready",
      payload: %{
        client_id: client_id,
        ready: true,
        capacity: capacity,
        in_queue: true,
        position: 1
      }
    }

    RedisPubSub.broadcast("client_status", "client_ready", payload)
    Logger.info("Broadcasted client status: #{inspect(payload)}")
  end

  def mark_as_not_ready(client_id) do
    # Store in ETS
    ClientApp.ClientStorage.store_status(client_id, false, 0, true, 1)

    # Broadcast via Redis PubSub
    payload = %{
      topic: "client_status",
      event: "client_ready",
      payload: %{
        client_id: client_id,
        ready: false,
        capacity: 0,
        in_queue: true,
        position: 1
      }
    }

    RedisPubSub.broadcast("client_status", "client_ready", payload)
    Logger.info("Broadcasted client status: #{inspect(payload)}")
  end
end
