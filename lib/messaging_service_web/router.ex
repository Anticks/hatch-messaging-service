defmodule MessagingServiceWeb.Router do
  use MessagingServiceWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api", MessagingServiceWeb do
    pipe_through :api

    # Outbound messages
    post "/messages/sms", MessageController, :send_sms
    post "/messages/email", MessageController, :send_email

    # Inbound webhooks
    post "/webhooks/sms", WebhookController, :receive_sms
    post "/webhooks/email", WebhookController, :receive_email

    # Conversations
    get "/conversations", ConversationController, :index
    get "/conversations/:id/messages", ConversationController, :messages
  end

  # Enable Swoosh mailbox preview in development
  if Application.compile_env(:messaging_service, :dev_routes) do
    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
