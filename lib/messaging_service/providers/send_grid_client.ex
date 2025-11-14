defmodule MessagingService.Providers.SendGridClient do
  @moduledoc """
  Mock SendGrid client for Email.
  Uses Req with retry middleware to demonstrate production-ready error handling.
  """

  @doc """
  Sends an email message with retry logic for transient failures.
  """
  @spec send_message(map()) :: {:ok, map()} | {:error, atom()}
  def send_message(params) do
    client()
    |> send_to_sendgrid(params)
  end

  defp client do
    Req.new(
      base_url: "https://api.sendgrid.com/v3",
      retry: :transient,
      max_retries: 3,
      retry_delay: fn attempt -> trunc(:math.pow(2, attempt) * 500) end,
      retry_log_level: :warning
    )
  end

  defp send_to_sendgrid(_req, _params) do
    # Mock: Always return success
    {:ok,
     %{
       "message_id" => "SG#{generate_id()}",
       "status" => "sent"
     }}
  end

  defp generate_id do
    :crypto.strong_rand_bytes(12) |> Base.encode16()
  end
end
