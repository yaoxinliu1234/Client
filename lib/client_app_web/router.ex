defmodule ClientAppWeb.Router do
  use ClientAppWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ClientAppWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", ClientAppWeb do
    pipe_through :browser

    get "/", PageController, :home
    live "/client", ClientLive
    live "/waiting", WaitingLive
    live "/ticketbuyingpage", TicketBuyingLive
    live "/welcome", WelcomeLive
    get "/queue_redirect", ClientController, :handle_queue_redirect
  end

  scope "/api", ClientAppWeb do
    pipe_through :api

    post "/client_ready", ClientController, :ready
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:client_app, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: ClientAppWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
