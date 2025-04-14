defmodule ClientApp.QueueClient do
  require Logger

  def notify_status_change(%{token: client_id, status: status, capacity: capacity, tokens: tokens}) do
    notify_status_change(client_id, status == :ready, capacity, tokens)
  end

  def notify_status_change(client_id, ready, capacity, tokens) do
    queue_url = Application.get_env(:client_app, :queue_url, "http://localhost:4000")
    url = "#{queue_url}/api/client_ready"
    body = Jason.encode!(%{
      client_id: client_id,
      ready: ready,
      capacity: capacity,
      tokens: tokens
    })

    headers = [
      {"Content-Type", "application/json"},
      {"Accept", "*/*"}
    ]

    case HTTPoison.post(url, body, headers) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        Logger.info("Successfully notified queue application: #{inspect(body)}")
        :ok
      {:ok, %HTTPoison.Response{status_code: status_code, body: body}} ->
        Logger.error("Queue application returned status #{status_code}: #{inspect(body)}")
        {:error, :queue_notification_failed}
      {:error, %HTTPoison.Error{reason: reason}} ->
        Logger.error("Failed to notify queue application: #{inspect(reason)}")
        {:error, :queue_notification_failed}
    end
  end
end
