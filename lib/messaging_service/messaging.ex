defmodule MessagingService.Messaging do
  @moduledoc """
  The Messaging context.
  """

  import Ecto.Query, warn: false

  alias MessagingService.Repo
  alias MessagingService.Messaging.Provider
  alias MessagingService.Messaging.Conversation
  alias MessagingService.Messaging.Message
  alias MessagingService.Messaging.ConversationParticipant

  @doc """
  Returns the list of providers.

  ## Examples

      iex> list_providers()
      [%Provider{}, ...]

  """
  @spec list_providers() :: [Provider.t()]
  def list_providers do
    Repo.all(Provider)
  end

  @doc """
  Gets a single provider.

  Raises `Ecto.NoResultsError` if the Provider does not exist.

  ## Examples

      iex> get_provider!(123)
      %Provider{}

      iex> get_provider!(456)
      ** (Ecto.NoResultsError)

  """
  @spec get_provider!(integer()) :: Provider.t()
  def get_provider!(id), do: Repo.get!(Provider, id)

  @doc """
  Gets a provider by type.
  """
  @spec get_provider_by_type(atom()) :: Provider.t() | nil
  def get_provider_by_type(type) do
    Repo.get_by(Provider, type: type, active: true)
  end

  @doc """
  Creates a provider.

  ## Examples

      iex> create_provider(%{field: value})
      {:ok, %Provider{}}

      iex> create_provider(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec create_provider(map()) :: {:ok, Provider.t()} | {:error, Ecto.Changeset.t()}
  def create_provider(attrs) do
    %Provider{}
    |> Provider.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a provider.

  ## Examples

      iex> update_provider(provider, %{field: new_value})
      {:ok, %Provider{}}

      iex> update_provider(provider, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec update_provider(Provider.t(), map()) :: {:ok, Provider.t()} | {:error, Ecto.Changeset.t()}
  def update_provider(%Provider{} = provider, attrs) do
    provider
    |> Provider.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a provider.

  ## Examples

      iex> delete_provider(provider)
      {:ok, %Provider{}}

      iex> delete_provider(provider)
      {:error, %Ecto.Changeset{}}

  """
  @spec delete_provider(Provider.t()) :: {:ok, Provider.t()} | {:error, Ecto.Changeset.t()}
  def delete_provider(%Provider{} = provider) do
    Repo.delete(provider)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking provider changes.

  ## Examples

      iex> change_provider(provider)
      %Ecto.Changeset{data: %Provider{}}

  """
  @spec change_provider(Provider.t(), map()) :: Ecto.Changeset.t()
  def change_provider(%Provider{} = provider, attrs \\ %{}) do
    Provider.changeset(provider, attrs)
  end

  @doc """
  Returns the list of conversations.

  ## Examples

      iex> list_conversations()
      [%Conversation{}, ...]

  """
  @spec list_conversations() :: [Conversation.t()]
  def list_conversations do
    Conversation
    |> order_by(desc: :updated_at)
    |> preload(:conversation_participants)
    |> Repo.all()
  end

  @doc """
  Gets a single conversation.

  Raises `Ecto.NoResultsError` if the Conversation does not exist.

  ## Examples

      iex> get_conversation!(123)
      %Conversation{}

      iex> get_conversation!(456)
      ** (Ecto.NoResultsError)

  """
  @spec get_conversation!(integer()) :: Conversation.t()
  def get_conversation!(id), do: Repo.get!(Conversation, id)

  @doc """
  Finds or creates a conversation based on participants.
  """
  @spec find_or_create_conversation(String.t(), String.t()) ::
          {:ok, Conversation.t()} | {:error, term()}
  def find_or_create_conversation(from, to) do
    participant_hash = generate_participant_hash(from, to)

    case Repo.get_by(Conversation, participant_hash: participant_hash) do
      nil -> create_conversation_with_participants(participant_hash, from, to)
      conversation -> {:ok, conversation}
    end
  end

  defp create_conversation_with_participants(participant_hash, from, to) do
    Repo.transaction(fn ->
      {:ok, conversation} =
        %Conversation{}
        |> Conversation.changeset(%{participant_hash: participant_hash})
        |> Repo.insert()

      # Create participant records
      create_conversation_participant(%{
        conversation_id: conversation.id,
        participant: normalize_participant(from),
        participant_type: determine_participant_type(from)
      })

      create_conversation_participant(%{
        conversation_id: conversation.id,
        participant: normalize_participant(to),
        participant_type: determine_participant_type(to)
      })

      conversation
    end)
  end

  defp generate_participant_hash(from, to) do
    [normalize_participant(from), normalize_participant(to)]
    |> Enum.sort()
    |> Enum.join(":")
    |> then(&:crypto.hash(:sha256, &1))
    |> Base.encode16(case: :lower)
  end

  defp normalize_participant(participant) do
    participant
    |> String.trim()
    |> String.downcase()
  end

  defp determine_participant_type(participant) do
    if String.contains?(participant, "@"), do: :email, else: :phone
  end

  @doc """
  Creates a conversation.

  ## Examples

      iex> create_conversation(%{field: value})
      {:ok, %Conversation{}}

      iex> create_conversation(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec create_conversation(map()) :: {:ok, Conversation.t()} | {:error, Ecto.Changeset.t()}
  def create_conversation(attrs) do
    %Conversation{}
    |> Conversation.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a conversation.

  ## Examples

      iex> update_conversation(conversation, %{field: new_value})
      {:ok, %Conversation{}}

      iex> update_conversation(conversation, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec update_conversation(Conversation.t(), map()) ::
          {:ok, Conversation.t()} | {:error, Ecto.Changeset.t()}
  def update_conversation(%Conversation{} = conversation, attrs) do
    conversation
    |> Conversation.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a conversation.

  ## Examples

      iex> delete_conversation(conversation)
      {:ok, %Conversation{}}

      iex> delete_conversation(conversation)
      {:error, %Ecto.Changeset{}}

  """
  @spec delete_conversation(Conversation.t()) ::
          {:ok, Conversation.t()} | {:error, Ecto.Changeset.t()}
  def delete_conversation(%Conversation{} = conversation) do
    Repo.delete(conversation)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking conversation changes.

  ## Examples

      iex> change_conversation(conversation)
      %Ecto.Changeset{data: %Conversation{}}

  """
  @spec change_conversation(Conversation.t(), map()) :: Ecto.Changeset.t()
  def change_conversation(%Conversation{} = conversation, attrs \\ %{}) do
    Conversation.changeset(conversation, attrs)
  end

  @doc """
  Returns the list of messages.

  ## Examples

      iex> list_messages()
      [%Message{}, ...]

  """
  @spec list_messages() :: [Message.t()]
  def list_messages do
    Repo.all(Message)
  end

  @doc """
  Gets a single message.

  Raises `Ecto.NoResultsError` if the Message does not exist.

  ## Examples

      iex> get_message!(123)
      %Message{}

      iex> get_message!(456)
      ** (Ecto.NoResultsError)

  """
  @spec get_message!(integer()) :: Message.t()
  def get_message!(id), do: Repo.get!(Message, id)

  @doc """
  Returns messages for a specific conversation ordered by timestamp.
  """
  @spec list_messages_for_conversation(integer()) :: [Message.t()]
  def list_messages_for_conversation(conversation_id) do
    Message
    |> where(conversation_id: ^conversation_id)
    |> order_by(asc: :timestamp)
    |> Repo.all()
  end

  @doc """
  Creates a message.

  ## Examples

      iex> create_message(%{field: value})
      {:ok, %Message{}}

      iex> create_message(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec create_message(map()) :: {:ok, Message.t()} | {:error, Ecto.Changeset.t()}
  def create_message(attrs) do
    %Message{}
    |> Message.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Creates an inbound message (from webhook).
  """
  @spec create_inbound_message(map()) ::
          {:ok, Message.t()} | {:error, Ecto.Changeset.t() | atom()}
  def create_inbound_message(attrs) do
    with {:ok, conversation} <-
           find_or_create_conversation(get_attr(attrs, :from), get_attr(attrs, :to)),
         {:ok, provider} <- fetch_provider(get_attr(attrs, :provider_type)) do
      create_message(%{
        conversation_id: conversation.id,
        provider_id: provider.id,
        provider_message_id: get_attr(attrs, :provider_message_id),
        direction: :inbound,
        from: get_attr(attrs, :from),
        to: get_attr(attrs, :to),
        body: get_attr(attrs, :body),
        attachments: get_attr(attrs, :attachments) || [],
        timestamp: parse_timestamp(get_attr(attrs, :timestamp)),
        status: :delivered
      })
    end
  end

  @doc """
  Creates an outbound message (to be sent to provider).
  """
  @spec create_outbound_message(map()) ::
          {:ok, Message.t()} | {:error, Ecto.Changeset.t() | atom()}
  def create_outbound_message(attrs) do
    with {:ok, conversation} <-
           find_or_create_conversation(get_attr(attrs, :from), get_attr(attrs, :to)),
         {:ok, provider} <- fetch_provider(get_attr(attrs, :provider_type)) do
      create_message(%{
        conversation_id: conversation.id,
        provider_id: provider.id,
        direction: :outbound,
        from: get_attr(attrs, :from),
        to: get_attr(attrs, :to),
        body: get_attr(attrs, :body),
        attachments: get_attr(attrs, :attachments) || [],
        timestamp: parse_timestamp(get_attr(attrs, :timestamp)) || DateTime.utc_now(),
        status: :pending
      })
    end
  end

  # Helper to get value from map with atom or string key
  defp get_attr(attrs, key) when is_atom(key) do
    Map.get(attrs, key) || Map.get(attrs, Atom.to_string(key))
  end

  # Wrap provider lookup in ok/error tuple for with statement
  defp fetch_provider(type) do
    case get_provider_by_type(type) do
      nil -> {:error, :provider_not_found}
      provider -> {:ok, provider}
    end
  end

  defp parse_timestamp(nil), do: DateTime.utc_now()
  defp parse_timestamp(%DateTime{} = dt), do: dt

  defp parse_timestamp(timestamp) when is_binary(timestamp) do
    case DateTime.from_iso8601(timestamp) do
      {:ok, dt, _} -> dt
      _ -> DateTime.utc_now()
    end
  end

  @doc """
  Updates a message.

  ## Examples

      iex> update_message(message, %{field: new_value})
      {:ok, %Message{}}

      iex> update_message(message, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec update_message(Message.t(), map()) :: {:ok, Message.t()} | {:error, Ecto.Changeset.t()}
  def update_message(%Message{} = message, attrs) do
    message
    |> Message.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Updates a message status and optionally sets provider_message_id.
  """
  @spec update_message_status(integer(), atom(), String.t() | nil) ::
          {:ok, Message.t()} | {:error, Ecto.Changeset.t()}
  def update_message_status(message_id, status, nil) do
    message_id
    |> get_message!()
    |> update_message(%{status: status})
  end

  def update_message_status(message_id, status, provider_message_id) do
    message_id
    |> get_message!()
    |> update_message(%{status: status, provider_message_id: provider_message_id})
  end

  @doc """
  Deletes a message.

  ## Examples

      iex> delete_message(message)
      {:ok, %Message{}}

      iex> delete_message(message)
      {:error, %Ecto.Changeset{}}

  """
  @spec delete_message(Message.t()) :: {:ok, Message.t()} | {:error, Ecto.Changeset.t()}
  def delete_message(%Message{} = message) do
    Repo.delete(message)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking message changes.

  ## Examples

      iex> change_message(message)
      %Ecto.Changeset{data: %Message{}}

  """
  @spec change_message(Message.t(), map()) :: Ecto.Changeset.t()
  def change_message(%Message{} = message, attrs \\ %{}) do
    Message.changeset(message, attrs)
  end

  @doc """
  Returns the list of conversation_participants.

  ## Examples

      iex> list_conversation_participants()
      [%ConversationParticipant{}, ...]

  """
  @spec list_conversation_participants() :: [ConversationParticipant.t()]
  def list_conversation_participants do
    Repo.all(ConversationParticipant)
  end

  @doc """
  Gets a single conversation_participant.

  Raises `Ecto.NoResultsError` if the Conversation participant does not exist.

  ## Examples

      iex> get_conversation_participant!(123)
      %ConversationParticipant{}

      iex> get_conversation_participant!(456)
      ** (Ecto.NoResultsError)

  """
  @spec get_conversation_participant!(integer()) :: ConversationParticipant.t()
  def get_conversation_participant!(id), do: Repo.get!(ConversationParticipant, id)

  @doc """
  Creates a conversation_participant.

  ## Examples

      iex> create_conversation_participant(%{field: value})
      {:ok, %ConversationParticipant{}}

      iex> create_conversation_participant(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec create_conversation_participant(map()) ::
          {:ok, ConversationParticipant.t()} | {:error, Ecto.Changeset.t()}
  def create_conversation_participant(attrs) do
    %ConversationParticipant{}
    |> ConversationParticipant.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a conversation_participant.

  ## Examples

      iex> update_conversation_participant(conversation_participant, %{field: new_value})
      {:ok, %ConversationParticipant{}}

      iex> update_conversation_participant(conversation_participant, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  @spec update_conversation_participant(ConversationParticipant.t(), map()) ::
          {:ok, ConversationParticipant.t()} | {:error, Ecto.Changeset.t()}
  def update_conversation_participant(
        %ConversationParticipant{} = conversation_participant,
        attrs
      ) do
    conversation_participant
    |> ConversationParticipant.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a conversation_participant.

  ## Examples

      iex> delete_conversation_participant(conversation_participant)
      {:ok, %ConversationParticipant{}}

      iex> delete_conversation_participant(conversation_participant)
      {:error, %Ecto.Changeset{}}

  """
  @spec delete_conversation_participant(ConversationParticipant.t()) ::
          {:ok, ConversationParticipant.t()} | {:error, Ecto.Changeset.t()}
  def delete_conversation_participant(%ConversationParticipant{} = conversation_participant) do
    Repo.delete(conversation_participant)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking conversation_participant changes.

  ## Examples

      iex> change_conversation_participant(conversation_participant)
      %Ecto.Changeset{data: %ConversationParticipant{}}

  """
  @spec change_conversation_participant(ConversationParticipant.t(), map()) ::
          Ecto.Changeset.t()
  def change_conversation_participant(
        %ConversationParticipant{} = conversation_participant,
        attrs \\ %{}
      ) do
    ConversationParticipant.changeset(conversation_participant, attrs)
  end
end

