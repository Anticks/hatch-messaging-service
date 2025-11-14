# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     MessagingService.Repo.insert!(%MessagingService.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias MessagingService.Messaging

# Idempotent provider creation
defmodule Seeds do
  def create_or_update_provider(attrs) do
    case Messaging.get_provider_by_type(attrs.type) do
      nil ->
        {:ok, provider} = Messaging.create_provider(attrs)
        IO.puts("✓ Created #{attrs.name} provider")
        provider

      existing ->
        IO.puts("✓ #{attrs.name} provider already exists")
        existing
    end
  end
end

# Create Twilio provider for SMS/MMS
Seeds.create_or_update_provider(%{
  name: "Twilio",
  type: :sms,
  active: true,
  config: %{
    "base_url" => "https://api.twilio.com/2010-04-01"
  }
})

# Create SendGrid provider for Email
Seeds.create_or_update_provider(%{
  name: "SendGrid",
  type: :email,
  active: true,
  config: %{
    "base_url" => "https://api.sendgrid.com/v3"
  }
})

IO.puts("✓ Database seeded successfully!")
