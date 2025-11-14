defmodule MessagingService.Providers.ProviderClient do
  @moduledoc """
  Client for sending messages to external providers (Twilio, SendGrid).
  This is a mock implementation for the interview project.
  """

  alias MessagingService.Providers.{TwilioClient, SendGridClient}

  @doc """
  Sends a message via the appropriate provider.
  """
  @spec send_message(:sms | :email, String.t(), map()) :: {:ok, map()} | {:error, atom()}
  def send_message(:sms, type, params) do
    TwilioClient.send_message(type, params)
  end

  def send_message(:email, _type, params) do
    SendGridClient.send_message(params)
  end
end

