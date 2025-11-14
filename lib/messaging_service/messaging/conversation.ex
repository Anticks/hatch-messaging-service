defmodule MessagingService.Messaging.Conversation do
  @moduledoc """
  Schema for conversations between participants.
  Groups messages by a unique participant hash.
  """
  use Ecto.Schema

  import Ecto.Changeset

  schema "conversations" do
    field :participant_hash, :string

    has_many :messages, MessagingService.Messaging.Message
    has_many :conversation_participants, MessagingService.Messaging.ConversationParticipant

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(conversation, attrs) do
    conversation
    |> cast(attrs, [:participant_hash])
    |> validate_required([:participant_hash])
    |> unique_constraint(:participant_hash)
  end
end

