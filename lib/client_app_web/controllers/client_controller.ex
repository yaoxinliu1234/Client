defmodule ClientAppWeb.ClientController do
  use ClientAppWeb, :controller

  def status(conn, _params) do
    json(conn, %{status: "ok"})
  end

  def ready(conn, %{"client_id" => client_id, "ready" => ready, "capacity" => _capacity}) do
    case ClientApp.Client.broadcast_status(client_id, if(ready, do: :ready, else: :not_ready)) do
      {:ok, client} ->
        json(conn, %{
          message: "Client ready status broadcasted to queue",
          status: "success",
          client: client
        })
      {:error, reason} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          message: "Failed to update client status",
          status: "error",
          reason: reason
        })
    end
  end

  def ready(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{
      message: "Missing required parameters",
      status: "error",
      required: ["client_id", "ready", "capacity"]
    })
  end

  def handle_queue_redirect(conn, %{"name" => name, "queue_token" => token}) do
    # Redirect to welcome page with name from queue
    redirect(conn, to: ~p"/welcome?name=#{name}&token=#{token}")
  end

  def handle_queue_redirect(conn, %{"queue_token" => token}) do
    # Fallback if name is not provided
    redirect(conn, to: ~p"/welcome?token=#{token}")
  end
end
