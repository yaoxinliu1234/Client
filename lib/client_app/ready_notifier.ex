defmodule ClientApp.ClientNotifier do
  alias HTTPoison

  def mark_as_ready(ready, capacity) do
    url = "http://localhost:4000/api/client_ready"

    # Prepare the payload to send
    payload = %{
      ready: ready,
      capacity: capacity
    }

    # Convert the payload to JSON using Jason
    json_payload = Jason.encode!(payload)

    # Send a POST request to the queue application
    HTTPoison.post(
      url,
      json_payload,
      [{"Content-Type", "application/json"}]
    )
  end
end
