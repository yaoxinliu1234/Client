defmodule ClientApp.QueueClient do
  require Logger
  @queue_url "http://localhost:4000"

  def notify_status_change(client) do
    url = "#{@queue_url}/api/client_ready"
    body = Jason.encode!(%{
      client_id: client.token,
      ready: client.status == :ready,
      capacity: client.capacity,
      tokens: client.tokens
    })

    # Convert headers to charlists as required by :httpc
    headers = [
      {'Content-Type', 'application/json'},
      {'Accept', '*/*'}
    ]

    case :httpc.request(:post, {String.to_charlist(url), headers, 'application/json', body}, [], []) do
      {:ok, {{_version, 200, _status}, _headers, body}} ->
        Logger.info("Successfully notified queue application: #{inspect(body)}")
        :ok
      error ->
        Logger.error("Failed to notify queue application: #{inspect(error)}")
        {:error, :queue_notification_failed}
    end
  end
end
