defmodule MessagingService.Messaging.ConversationParticipant do
  @moduledoc """
  Schema for participants in a conversation.
  Tracks phone numbers or email addresses involved in a conversation.
  """
  use Ecto.Schema

  import Ecto.Changeset

  schema "conversation_participants" do
    field :participant, :string
    field :participant_type, Ecto.Enum, values: [:phone, :email]

    belongs_to :conversation, MessagingService.Messaging.Conversation
  end

  @doc false
  def changeset(conversation_participant, attrs) do
    conversation_participant
    |> cast(attrs, [:conversation_id, :participant, :participant_type])
    |> validate_required([:conversation_id, :participant, :participant_type])
    |> foreign_key_constraint(:conversation_id)
    |> unique_constraint([:conversation_id, :participant])
  end
end

