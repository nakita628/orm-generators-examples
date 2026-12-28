defmodule Rallly.ScheduledEventInvite do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Rallly.PrismaDateTime, autogenerate: {Rallly.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          uid: String.t(),
          token: String.t(),
          invitee_name: String.t(),
          invitee_email: String.t(),
          invitee_time_zone: String.t() | nil,
          invitee_locale: String.t() | nil,
          on_guest_list: boolean(),
          status: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          scheduled_event: Rallly.ScheduledEvent.t() | nil,
          user: Rallly.User.t() | nil
        }

  schema "scheduled_event_invites" do
    field(:id, :string, primary_key: true)
    field(:uid, :string)
    # Per registration link: grants access to this registration without a session. App minted at creation, CSPRNG alphanumeric ≥32 chars (nanoid customAlphabet), never a DB default so a code path that forgets to mint is caught. Rows that predate minting were backfilled with gen_random_uuid() hex
    field(:token, :string)
    field(:invitee_name, :string)
    field(:invitee_email, :string)
    field(:invitee_time_zone, :string)
    field(:invitee_locale, :string)
    # The host chose to invite this person when booking. An event has an invite for every participant with an email, including those the host left out, so only these may be named to other guests or added to a calendar event
    field(:on_guest_list, :boolean, default: false)
    field(:status, Ecto.Enum, values: [:pending, :accepted, :declined, :tentative], default: :pending)
    belongs_to(:scheduled_event, Rallly.ScheduledEvent, foreign_key: :scheduled_event_id, type: :string)
    belongs_to(:user, Rallly.User, foreign_key: :invitee_id, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end