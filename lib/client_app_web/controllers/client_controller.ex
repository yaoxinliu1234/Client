defmodule ClientAppWeb.ClientController do
  use ClientAppWeb, :controller

  def status(conn, _params) do
    # Fetch the current status from the StatusStore process
    status = get_status_from_liveview()
    json(conn, %{"status" => status})
  end

  defp get_status_from_liveview do
    # Fetch status and handle nil cases properly
    case ClientApp.StatusStore.get_status() do
      nil -> "Not Ready"
      status -> status
    end
  end
end
