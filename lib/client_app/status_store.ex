defmodule ClientApp.StatusStore do
  use Agent

  @doc """
  Starts the agent with an initial status of "Not Ready".
  """
  def start_link(_) do
    Agent.start_link(fn -> "Not Ready" end, name: __MODULE__)
  end

  @doc """
  Ensures that the agent exists before accessing it.
  """
  def ensure_exists() do
    unless Process.whereis(__MODULE__) do
      start_link(nil)
    end
  end

  @doc """
  Retrieves the current status.
  """
  def get_status do
    Agent.get(__MODULE__, fn state -> state end)
  end

  @doc """
  Updates the status to a new value.
  """
  def set_status(new_status) do
    Agent.update(__MODULE__, fn _ -> new_status end)
  end
end
