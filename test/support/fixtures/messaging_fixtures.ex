defmodule MessagingService.MessagingFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `MessagingService.Messaging` context.
  """

  alias MessagingService.Messaging

  @doc """
  Generate a provider.
  """
  def provider_fixture(attrs \\ %{}) do
    {:ok, provider} =
      attrs
      |> Enum.into(%{
        active: true,
        config: %{},
        name: "some name",
        type: :sms
      })
      |> Messaging.create_provider()

    provider
  end

  @doc """
  Generate a conversation.
  """
  def conversation_fixture(attrs \\ %{}) do
    {:ok, conversation} =
      attrs
      |> Enum.into(%{
        participant_hash: "some participant_hash"
      })
      |> Messaging.create_conversation()

    conversation
  end

  @doc """
  Generate a message.
  """
  def message_fixture(attrs \\ %{}) do
    provider = provider_fixture()
    conversation = conversation_fixture()

    {:ok, message} =
      attrs
      |> Enum.into(%{
        conversation_id: conversation.id,
        provider_id: provider.id,
        attachments: ["option1", "option2"],
        body: "some body",
        direction: :inbound,
        from: "some from",
        provider_message_id: "some provider_message_id",
        status: :delivered,
        timestamp: ~U[2025-11-12 20:13:00.000000Z],
        to: "some to"
      })
      |> Messaging.create_message()

    message
  end

  @doc """
  Generate a conversation_participant.
  """
  def conversation_participant_fixture(attrs \\ %{}) do
    conversation = conversation_fixture()

    {:ok, conversation_participant} =
      attrs
      |> Enum.into(%{
        conversation_id: conversation.id,
        participant: "some participant",
        participant_type: :phone
      })
      |> Messaging.create_conversation_participant()

    conversation_participant
  end
end
