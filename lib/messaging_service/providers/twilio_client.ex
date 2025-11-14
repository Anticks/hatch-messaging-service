defmodule MessagingService.Providers.TwilioClient do
  @moduledoc """
  Mock Twilio client for SMS/MMS.
  Uses Req with retry middleware to demonstrate production-ready error handling.
  """

  @doc """
  Sends an SMS or MMS message with retry logic for transient failures.
  """
  @spec send_message(String.t(), map()) :: {:ok, map()} | {:error, atom()}
  def send_message(type, params) do
    client()
    |> send_to_twilio(type, params)
  end

  defp client() do
    Req.new(
      base_url: "https://api.twilio.com/2010-04-01",
      retry: :transient,
      max_retries: 3,
      retry_delay: fn attempt -> trunc(:math.pow(2, attempt) * 500) end,
      retry_log_level: :warning
    )
  end

  defp send_to_twilio(_req, type, _params) do
    # Mock: Always return success
    {:ok,
     %{
       "message_id" => "SM#{generate_id()}",
       "status" => "sent",
       "type" => type
     }}
  end

  defp generate_id do
    :crypto.strong_rand_bytes(12) |> Base.encode16()
  end
end
