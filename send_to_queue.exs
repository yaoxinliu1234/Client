#! /usr/bin/env elixir

Logger.configure(level: :debug)
Application.ensure_all_started(:httpc)

# Configure :httpc
:httpc.set_options([
  {:timeout, 5000},
  {:connect_timeout, 5000},
  {:ssl, [{:verify, :verify_none}]}
])

defmodule SendToQueue do
  require Logger

  @queue_url "http://localhost:4000/api/client_ready"

  def send_message(client_id, ready, capacity) do
    Logger.info("""
    📤 Sending message to queue:
    ----------------------------------------
    Token: #{client_id}
    Ready: #{ready}
    Capacity: #{capacity}
    URL: #{@queue_url}
    ----------------------------------------
    """)

    # Manually construct JSON string
    body = "{\"client_id\":\"#{client_id}\",\"ready\":#{ready},\"capacity\":#{capacity}}"

    # Use charlists for headers as required by :httpc
    headers = [
      {~c"content-type", ~c"application/json"},
      {~c"accept", ~c"*/*"},
      {~c"user-agent", ~c"elixir"}
    ]

    case :httpc.request(:post, {String.to_charlist(@queue_url), headers, [], String.to_charlist(body)}, [], []) do
      {:ok, {{~c"HTTP/1.1", 200, _}, _headers, response}} ->
        Logger.info("✅ Successfully sent message to queue")
        Logger.info("Response: #{response}")
        {:ok, response}
      {:ok, {{~c"HTTP/1.1", status, _}, _headers, response}} ->
        Logger.error("⚠️ Failed to send message. Status: #{status}")
        Logger.error("Response: #{response}")
        {:error, {status, response}}
      {:error, reason} ->
        Logger.error("❌ Error sending message: #{inspect(reason)}")
        {:error, reason}
    end
  end
end
