defmodule MessagingServiceWeb.ConversationController do
  @moduledoc """
  Controller for managing conversations and their messages.

  Provides endpoints to:
  - List all conversations
  - Get messages for a specific conversation
  """
  use MessagingServiceWeb, :controller

  alias MessagingService.Messaging

  @doc """
  Lists all conversations.
  """
  @spec index(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def index(conn, _params) do
    conversations = Messaging.list_conversations()

    json(conn, %{
      conversations: Enum.map(conversations, &format_conversation/1)
    })
  end

  @doc """
  Lists messages for a specific conversation.
  """
  @spec messages(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def messages(conn, %{"id" => id}) do
    messages = Messaging.list_messages_for_conversation(id)

    json(conn, %{
      messages: Enum.map(messages, &format_message/1)
    })
  end

  defp format_conversation(conversation) do
    %{
      id: conversation.id,
      participant_hash: conversation.participant_hash,
      participants: Enum.map(conversation.conversation_participants, & &1.participant),
      updated_at: conversation.updated_at
    }
  end

  defp format_message(message) do
    %{
      id: message.id,
      from: message.from,
      to: message.to,
      body: message.body,
      direction: message.direction,
      timestamp: message.timestamp,
      attachments: message.attachments
    }
  end
end
