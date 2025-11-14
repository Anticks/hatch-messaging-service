defmodule MessagingService.Messaging.Provider do
  @moduledoc """
  Schema for messaging providers (Twilio, SendGrid).
  Stores provider configuration and active status.
  """
  use Ecto.Schema

  import Ecto.Changeset

  schema "providers" do
    field :name, :string
    field :type, Ecto.Enum, values: [:sms, :email]
    field :config, :map
    field :active, :boolean, default: true

    has_many :messages, MessagingService.Messaging.Message

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(provider, attrs) do
    provider
    |> cast(attrs, [:name, :type, :config, :active])
    |> validate_required([:name, :type])
  end
end

