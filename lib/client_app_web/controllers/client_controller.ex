defmodule ClientAppWeb.ClientController do
  use ClientAppWeb, :controller

  def status(conn, _params) do
    json(conn, %{status: "ready"})
  end
end
