defmodule MessagingService.Repo.Migrations.CreateProviders do
  use Ecto.Migration

  def change do
    create table(:providers) do
      add :name, :string, null: false
      add :type, :string, null: false
      add :config, :map, default: %{}
      add :active, :boolean, default: true

      timestamps(type: :utc_datetime_usec)
    end

    create index(:providers, [:name])
    create index(:providers, [:type])
  end
end

