defmodule MessagingService.Repo.Migrations.CreateConversationParticipants do
  use Ecto.Migration

  def change do
    create table(:conversation_participants) do
      add :conversation_id, references(:conversations, on_delete: :delete_all), null: false
      add :participant, :string, null: false
      add :participant_type, :string, null: false
    end

    create index(:conversation_participants, [:conversation_id])
    create index(:conversation_participants, [:participant])
    create unique_index(:conversation_participants, [:conversation_id, :participant])
  end
end
