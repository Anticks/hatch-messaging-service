defmodule MessagingService.Repo.Migrations.CreateConversations do
  use Ecto.Migration

  def change do
    create table(:conversations) do
      add :participant_hash, :string, null: false

      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:conversations, [:participant_hash])
  end
end

