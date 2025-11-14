defmodule MessagingService.MessagingTest do
  use MessagingService.DataCase

  alias MessagingService.Messaging

  describe "providers" do
    alias MessagingService.Messaging.Provider

    import MessagingService.MessagingFixtures

    @invalid_attrs %{active: nil, name: nil, type: nil, config: nil}

    test "list_providers/0 returns all providers" do
      provider = provider_fixture()
      assert Messaging.list_providers() == [provider]
    end

    test "get_provider!/1 returns the provider with given id" do
      provider = provider_fixture()
      assert Messaging.get_provider!(provider.id) == provider
    end

    test "create_provider/1 with valid data creates a provider" do
      valid_attrs = %{active: true, name: "some name", type: :sms, config: %{}}

      assert {:ok, %Provider{} = provider} = Messaging.create_provider(valid_attrs)
      assert provider.active == true
      assert provider.name == "some name"
      assert provider.type == :sms
      assert provider.config == %{}
    end

    test "create_provider/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Messaging.create_provider(@invalid_attrs)
    end

    test "update_provider/2 with valid data updates the provider" do
      provider = provider_fixture()
      update_attrs = %{active: false, name: "some updated name", type: :email, config: %{}}

      assert {:ok, %Provider{} = provider} = Messaging.update_provider(provider, update_attrs)
      assert provider.active == false
      assert provider.name == "some updated name"
      assert provider.type == :email
      assert provider.config == %{}
    end

    test "update_provider/2 with invalid data returns error changeset" do
      provider = provider_fixture()
      assert {:error, %Ecto.Changeset{}} = Messaging.update_provider(provider, @invalid_attrs)
      assert provider == Messaging.get_provider!(provider.id)
    end

    test "delete_provider/1 deletes the provider" do
      provider = provider_fixture()
      assert {:ok, %Provider{}} = Messaging.delete_provider(provider)
      assert_raise Ecto.NoResultsError, fn -> Messaging.get_provider!(provider.id) end
    end

    test "change_provider/1 returns a provider changeset" do
      provider = provider_fixture()
      assert %Ecto.Changeset{} = Messaging.change_provider(provider)
    end
  end

  describe "conversations" do
    alias MessagingService.Messaging.Conversation

    import MessagingService.MessagingFixtures

    @invalid_attrs %{participant_hash: nil}

    test "list_conversations/0 returns all conversations" do
      conversation = conversation_fixture()
      [result] = Messaging.list_conversations()

      assert result.id == conversation.id
      assert result.participant_hash == conversation.participant_hash
      assert result.conversation_participants == []
    end

    test "get_conversation!/1 returns the conversation with given id" do
      conversation = conversation_fixture()
      assert Messaging.get_conversation!(conversation.id) == conversation
    end

    test "create_conversation/1 with valid data creates a conversation" do
      valid_attrs = %{participant_hash: "some participant_hash"}

      assert {:ok, %Conversation{} = conversation} = Messaging.create_conversation(valid_attrs)
      assert conversation.participant_hash == "some participant_hash"
    end

    test "create_conversation/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Messaging.create_conversation(@invalid_attrs)
    end

    test "update_conversation/2 with valid data updates the conversation" do
      conversation = conversation_fixture()
      update_attrs = %{participant_hash: "some updated participant_hash"}

      assert {:ok, %Conversation{} = conversation} =
               Messaging.update_conversation(conversation, update_attrs)

      assert conversation.participant_hash == "some updated participant_hash"
    end

    test "update_conversation/2 with invalid data returns error changeset" do
      conversation = conversation_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Messaging.update_conversation(conversation, @invalid_attrs)

      assert conversation == Messaging.get_conversation!(conversation.id)
    end

    test "delete_conversation/1 deletes the conversation" do
      conversation = conversation_fixture()
      assert {:ok, %Conversation{}} = Messaging.delete_conversation(conversation)
      assert_raise Ecto.NoResultsError, fn -> Messaging.get_conversation!(conversation.id) end
    end

    test "change_conversation/1 returns a conversation changeset" do
      conversation = conversation_fixture()
      assert %Ecto.Changeset{} = Messaging.change_conversation(conversation)
    end
  end

  describe "messages" do
    alias MessagingService.Messaging.Message

    import MessagingService.MessagingFixtures

    @invalid_attrs %{
      status: nil,
      timestamp: nil,
      body: nil,
      to: nil,
      from: nil,
      direction: nil,
      provider_message_id: nil,
      attachments: nil
    }

    test "list_messages/0 returns all messages" do
      message = message_fixture()
      assert Messaging.list_messages() == [message]
    end

    test "get_message!/1 returns the message with given id" do
      message = message_fixture()
      assert Messaging.get_message!(message.id) == message
    end

    test "create_message/1 with valid data creates a message" do
      provider = provider_fixture()
      conversation = conversation_fixture()

      valid_attrs = %{
        conversation_id: conversation.id,
        provider_id: provider.id,
        status: :delivered,
        timestamp: ~U[2025-11-12 20:13:00.000000Z],
        body: "some body",
        to: "some to",
        from: "some from",
        direction: :inbound,
        provider_message_id: "some provider_message_id",
        attachments: ["option1", "option2"]
      }

      assert {:ok, %Message{} = message} = Messaging.create_message(valid_attrs)
      assert message.status == :delivered
      assert message.timestamp == ~U[2025-11-12 20:13:00.000000Z]
      assert message.body == "some body"
      assert message.to == "some to"
      assert message.from == "some from"
      assert message.direction == :inbound
      assert message.provider_message_id == "some provider_message_id"
      assert message.attachments == ["option1", "option2"]
    end

    test "create_message/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Messaging.create_message(@invalid_attrs)
    end

    test "update_message/2 with valid data updates the message" do
      message = message_fixture()

      update_attrs = %{
        status: :sent,
        timestamp: ~U[2025-11-13 20:13:00.000000Z],
        body: "some updated body",
        to: "some updated to",
        from: "some updated from",
        direction: :outbound,
        provider_message_id: "some updated provider_message_id",
        attachments: ["option1"]
      }

      assert {:ok, %Message{} = message} = Messaging.update_message(message, update_attrs)
      assert message.status == :sent
      assert message.timestamp == ~U[2025-11-13 20:13:00.000000Z]
      assert message.body == "some updated body"
      assert message.to == "some updated to"
      assert message.from == "some updated from"
      assert message.direction == :outbound
      assert message.provider_message_id == "some updated provider_message_id"
      assert message.attachments == ["option1"]
    end

    test "update_message/2 with invalid data returns error changeset" do
      message = message_fixture()
      assert {:error, %Ecto.Changeset{}} = Messaging.update_message(message, @invalid_attrs)
      assert message == Messaging.get_message!(message.id)
    end

    test "delete_message/1 deletes the message" do
      message = message_fixture()
      assert {:ok, %Message{}} = Messaging.delete_message(message)
      assert_raise Ecto.NoResultsError, fn -> Messaging.get_message!(message.id) end
    end

    test "change_message/1 returns a message changeset" do
      message = message_fixture()
      assert %Ecto.Changeset{} = Messaging.change_message(message)
    end
  end

  describe "conversation_participants" do
    alias MessagingService.Messaging.ConversationParticipant

    import MessagingService.MessagingFixtures

    @invalid_attrs %{participant: nil, participant_type: nil}

    test "list_conversation_participants/0 returns all conversation_participants" do
      conversation_participant = conversation_participant_fixture()
      assert Messaging.list_conversation_participants() == [conversation_participant]
    end

    test "get_conversation_participant!/1 returns the conversation_participant with given id" do
      conversation_participant = conversation_participant_fixture()

      assert Messaging.get_conversation_participant!(conversation_participant.id) ==
               conversation_participant
    end

    test "create_conversation_participant/1 with valid data creates a conversation_participant" do
      conversation = conversation_fixture()

      valid_attrs = %{
        conversation_id: conversation.id,
        participant: "some participant",
        participant_type: :phone
      }

      assert {:ok, %ConversationParticipant{} = conversation_participant} =
               Messaging.create_conversation_participant(valid_attrs)

      assert conversation_participant.participant == "some participant"
      assert conversation_participant.participant_type == :phone
    end

    test "create_conversation_participant/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               Messaging.create_conversation_participant(@invalid_attrs)
    end

    test "update_conversation_participant/2 with valid data updates the conversation_participant" do
      conversation_participant = conversation_participant_fixture()
      update_attrs = %{participant: "some updated participant", participant_type: :email}

      assert {:ok, %ConversationParticipant{} = conversation_participant} =
               Messaging.update_conversation_participant(conversation_participant, update_attrs)

      assert conversation_participant.participant == "some updated participant"
      assert conversation_participant.participant_type == :email
    end

    test "update_conversation_participant/2 with invalid data returns error changeset" do
      conversation_participant = conversation_participant_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Messaging.update_conversation_participant(conversation_participant, @invalid_attrs)

      assert conversation_participant ==
               Messaging.get_conversation_participant!(conversation_participant.id)
    end

    test "delete_conversation_participant/1 deletes the conversation_participant" do
      conversation_participant = conversation_participant_fixture()

      assert {:ok, %ConversationParticipant{}} =
               Messaging.delete_conversation_participant(conversation_participant)

      assert_raise Ecto.NoResultsError, fn ->
        Messaging.get_conversation_participant!(conversation_participant.id)
      end
    end

    test "change_conversation_participant/1 returns a conversation_participant changeset" do
      conversation_participant = conversation_participant_fixture()

      assert %Ecto.Changeset{} =
               Messaging.change_conversation_participant(conversation_participant)
    end
  end
end
