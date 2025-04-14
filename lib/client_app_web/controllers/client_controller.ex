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

  def handle_queue_redirect(conn, %{"client_id" => client_id, "queue_token" => token}) do
    # No verification needed as per requirements
    # Just redirect to ticket buying page
    redirect(conn, to: ~p"/ticketbuyingpage?client_id=#{client_id}&token=#{token}")
  end
end
