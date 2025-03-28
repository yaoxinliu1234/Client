defmodule ClientApp.RedisPubSub do
  use GenServer
  require Logger

  def start_link(_) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  @impl true
  def init(_) do
    # Connect to Redis
    case Redix.start_link(host: "localhost", port: 6379, name: :redix) do
      {:ok, conn} ->
        Logger.info("Connected to Redis")
        {:ok, %{conn: conn}}
      {:error, reason} ->
        Logger.error("Failed to connect to Redis: #{inspect(reason)}")
        {:stop, reason}
    end
  end

  def broadcast(topic, _event, payload) do
    case Redix.command(:redix, ["PUBLISH", "pubsub:#{topic}", Jason.encode!(payload)]) do
      {:ok, 0} ->
        Logger.warning("No subscribers for topic: #{topic}")
        :ok
      {:ok, n} ->
        Logger.info("Broadcasted to #{n} subscribers on topic: #{topic}")
        :ok
      {:error, reason} ->
        Logger.error("Failed to broadcast: #{inspect(reason)}")
        {:error, reason}
    end
  end

  @impl true
  def handle_info({:redix_pubsub, _pid, :subscribed, %{channel: channel}}, state) do
    Logger.info("Successfully subscribed to Redis channel: #{channel}")
    {:noreply, state}
  end

  @impl true
  def handle_info({:redix_pubsub, _pid, :message, %{channel: channel, payload: payload}}, state) do
    Logger.info("Received message on channel #{channel}: #{payload}")
    {:noreply, state}
  end

  @impl true
  def handle_info(msg, state) do
    Logger.info("Unhandled message in RedisPubSub: #{inspect(msg)}")
    {:noreply, state}
  end
end
