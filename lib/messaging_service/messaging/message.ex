defmodule MessagingService.Messaging.Message do
  @moduledoc """
  Schema for SMS, MMS, and Email messages.
  Tracks both inbound and outbound messages with their delivery status.
  """
  use Ecto.Schema

  import Ecto.Changeset

  schema "messages" do
    field :provider_message_id, :string
    field :direction, Ecto.Enum, values: [:inbound, :outbound]
    field :from, :string
    field :to, :string
    field :body, :string
    field :attachments, {:array, :string}, default: []
    field :timestamp, :utc_datetime_usec
    field :status, Ecto.Enum, values: [:pending, :sent, :failed, :delivered]

    belongs_to :conversation, MessagingService.Messaging.Conversation
    belongs_to :provider, MessagingService.Messaging.Provider

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(message, attrs) do
    message
    |> cast(attrs, [
      :conversation_id,
      :provider_id,
      :provider_message_id,
      :direction,
      :from,
      :to,
      :body,
      :attachments,
      :timestamp,
      :status
    ])
    |> validate_required([
      :conversation_id,
      :provider_id,
      :direction,
      :from,
      :to,
      :body,
      :timestamp
    ])
    |> foreign_key_constraint(:conversation_id)
    |> foreign_key_constraint(:provider_id)
    |> unique_constraint([:provider_id, :provider_message_id], name: :unique_provider_message)
  end
end
