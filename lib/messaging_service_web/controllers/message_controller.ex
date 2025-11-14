defmodule MessagingServiceWeb.MessageController do
  @moduledoc """
  Controller for sending outbound messages via external providers.

  Handles:
  - Sending SMS/MMS messages via Twilio
  - Sending email messages via SendGrid
  - Error handling for provider failures (rate limits, server errors)
  """
  use MessagingServiceWeb, :controller

  alias MessagingService.Messaging
  alias MessagingService.Providers.ProviderClient

  @doc """
  Sends an SMS or MMS message.
  """
  @spec send_sms(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def send_sms(conn, params) do
    message_type = params["type"] || "sms"

    attrs = %{
      provider_type: :sms,
      from: params["from"],
      to: params["to"],
      body: params["body"],
      attachments: params["attachments"] || [],
      timestamp: params["timestamp"]
    }

    with {:ok, message} <- Messaging.create_outbound_message(attrs),
         {:ok, provider_response} <- ProviderClient.send_message(:sms, message_type, params) do
      Messaging.update_message_status(message.id, :sent, provider_response["message_id"])

      conn
      |> put_status(:created)
      |> json(%{
        id: message.id,
        status: "sent",
        provider_message_id: provider_response["message_id"]
      })
    else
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
  Sends an email message.
  """
  @spec send_email(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def send_email(conn, params) do
    attrs = %{
      provider_type: :email,
      from: params["from"],
      to: params["to"],
      body: params["body"],
      attachments: params["attachments"] || [],
      timestamp: params["timestamp"]
    }

    with {:ok, message} <- Messaging.create_outbound_message(attrs),
         {:ok, provider_response} <- ProviderClient.send_message(:email, "email", params) do
      Messaging.update_message_status(message.id, :sent, provider_response["message_id"])

      conn
      |> put_status(:created)
      |> json(%{
        id: message.id,
        status: "sent",
        provider_message_id: provider_response["message_id"]
      })
    else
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
