#! /usr/bin/env elixir

defmodule TestSend do
  def main([token, ready, capacity]) do
    ready = String.downcase(ready) == "true"
    capacity = String.to_integer(capacity)

    IO.puts """

    🚀 Sending request to queue:
    ----------------------------------------
    Token: #{token}
    Ready: #{ready}
    Capacity: #{capacity}
    ----------------------------------------
    """

    case SendToQueue.send_message(token, ready, capacity) do
      {:ok, response} ->
        IO.puts """

        ✅ Successfully sent message
        ----------------------------------------
        Response: #{response}
        ----------------------------------------
        """
      {:error, error} ->
        IO.puts """

        ❌ Failed to send message
        ----------------------------------------
        Error: #{inspect(error)}
        ----------------------------------------
        """
    end
  end

  def main(_) do
    IO.puts "Usage: elixir test_send.exs <token> <ready> <capacity>"
    IO.puts "Example: elixir test_send.exs client_123 true 10"
  end
end

TestSend.main(System.argv())
