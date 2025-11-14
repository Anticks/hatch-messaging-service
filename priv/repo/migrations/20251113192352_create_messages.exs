defmodule MessagingService.Repo.Migrations.CreateMessages do
  use Ecto.Migration

  def change do
    create table(:messages) do
      add :conversation_id, references(:conversations, on_delete: :delete_all), null: false
      add :provider_id, references(:providers, on_delete: :restrict), null: false
      add :provider_message_id, :string
      add :direction, :string, null: false
      add :from, :string, null: false
      add :to, :string, null: false
      add :body, :text, null: false
      add :attachments, {:array, :string}, default: []
      add :timestamp, :utc_datetime_usec, null: false
      add :status, :string, default: "pending"

      timestamps(type: :utc_datetime_usec)
    end

    create index(:messages, [:conversation_id])
    create index(:messages, [:provider_id])
    create index(:messages, [:provider_message_id])
    create index(:messages, [:timestamp])

    create unique_index(:messages, [:provider_id, :provider_message_id],
             name: :unique_provider_message,
             where: "provider_message_id IS NOT NULL"
           )
  end
end

