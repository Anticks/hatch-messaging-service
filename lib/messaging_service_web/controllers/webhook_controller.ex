defmodule MessagingServiceWeb.WebhookController do
  @moduledoc """
  Controller for receiving inbound messages from external providers via webhooks.

  Handles:
  - Inbound SMS/MMS webhooks from Twilio
  - Inbound email webhooks from SendGrid
  - Creates conversations and stores messages
  """
  use MessagingServiceWeb, :controller

  alias MessagingService.Messaging

  @doc """
  Receives an inbound SMS or MMS message from webhook.
  """
  @spec receive_sms(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def receive_sms(conn, params) do
    attrs = %{
      provider_type: :sms,
      provider_message_id: params["messaging_provider_id"],
      from: params["from"],
      to: params["to"],
      body: params["body"],
      attachments: params["attachments"] || [],
      timestamp: params["timestamp"]
    }

    case Messaging.create_inbound_message(attrs) do
      {:ok, message} ->
        conn
        |> put_status(:created)
        |> json(%{
          id: message.id,
          status: "received"
        })

      {:error, %Ecto.Changeset{} = changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: translate_errors(changeset)})

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: to_string(reason)})
    end
  end

  @doc """
  Receives an inbound email message from webhook.
  """
  @spec receive_email(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def receive_email(conn, params) do
    attrs = %{
      provider_type: :email,
      provider_message_id: params["xillio_id"],
      from: params["from"],
      to: params["to"],
      body: params["body"],
      attachments: params["attachments"] || [],
      timestamp: params["timestamp"]
    }

    case Messaging.create_inbound_message(attrs) do
      {:ok, message} ->
        conn
        |> put_status(:created)
        |> json(%{
          id: message.id,
          status: "received"
        })

      {:error, %Ecto.Changeset{} = changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: translate_errors(changeset)})

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: to_string(reason)})
    end
  end

  defp translate_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
  end
end
