defmodule Rallly.CalendarEntry do
  @moduledoc """
  The copy of an event in its host's own calendar. The calendar provider
  invites the guests from it.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Rallly.PrismaDateTime, autogenerate: {Rallly.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          provider: String.t(),
          provider_account_id: String.t(),
          provider_calendar_id: String.t(),
          provider_event_id: String.t(),
          time_zone: String.t() | nil,
          url: String.t() | nil,
          status: atom(),
          failure_reason: String.t() | nil,
          notify_guests: boolean(),
          attempts: integer(),
          next_attempt_at: DateTime.t() | nil,
          claimed_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          scheduled_event: Rallly.ScheduledEvent.t() | nil,
          user: Rallly.User.t() | nil
        }

  schema "calendar_entries" do
    field(:id, :string, primary_key: true)
    field(:provider, :string)
    # The account rather than the connection, so an account that is disconnected and connected again can still remove the event
    field(:provider_account_id, :string)
    field(:provider_calendar_id, :string)
    # Chosen by Rallly before the request, so a repeated create cannot make a second event
    field(:provider_event_id, :string)
    # Anchors a floating time, fixed at booking so the event matches the meeting
    field(:time_zone, :string)
    # Where the host opens it. Set once the provider confirmed the event
    field(:url, :string)
    field(:status, Ecto.Enum, values: [:pending, :created, :failed, :removing, :removed, :remove_failed], default: :pending)
    # Why it could not be created. Set means the guests got Rallly's invites
    field(:failure_reason, :string)
    # Whether the provider tells the guests when the event is removed
    field(:notify_guests, :boolean, default: true)
    # Tries at removing it
    field(:attempts, :integer, default: 0)
    field(:next_attempt_at, Rallly.PrismaDateTime)
    field(:claimed_at, Rallly.PrismaDateTime)
    belongs_to(:scheduled_event, Rallly.ScheduledEvent, foreign_key: :scheduled_event_id, type: :string)
    # Whose calendar it is in: the poll owner at booking, not whoever booked
    belongs_to(:user, Rallly.User, foreign_key: :user_id, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end