defmodule Rallly.Poll do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Rallly.PrismaDateTime, autogenerate: {Rallly.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          deadline: DateTime.t() | nil,
          title: String.t(),
          description: String.t() | nil,
          location: String.t() | nil,
          conferencing: map() | list() | String.t() | number() | boolean() | nil,
          recovery_email: String.t() | nil,
          time_zone: String.t() | nil,
          display_time_zone: String.t() | nil,
          floating: boolean(),
          status: atom(),
          closed_reason: atom() | nil,
          kind: atom(),
          deleted: boolean(),
          deleted_at: DateTime.t() | nil,
          event_id: String.t() | nil,
          hide_participants: boolean(),
          hide_scores: boolean(),
          results_visibility: atom(),
          disable_comments: boolean(),
          require_participant_email: boolean(),
          allow_tentative_votes: boolean(),
          muted: boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          user: Rallly.User.t() | nil,
          scheduled_event: Rallly.ScheduledEvent.t() | nil,
          space: Rallly.Space.t() | nil,
          options: [Rallly.Option.t()],
          participants: [Rallly.Participant.t()],
          comments: [Rallly.Comment.t()],
          votes: [Rallly.Vote.t()],
          invites: [Rallly.PollInvite.t()],
          activities: [Rallly.PollActivity.t()]
        }

  schema "polls" do
    field(:id, :string, primary_key: true)
    field(:deadline, Rallly.PrismaDateTime)
    field(:title, :string)
    field(:description, :string)
    field(:location, :string)
    # What the organizer asked for: a provider to mint a link with at
    # finalize ("zoom" | "meet" | "teams" | "webex"), or a link they pasted
    # themselves.
    field(:conferencing, Rallly.PrismaJson)
    # Unverified address a guest gave when creating the poll. Whoever logs in
    # with it can add the poll to their account; never shown or emailed.
    field(:recovery_email, :string)
    # Zone the times were entered in. Null for date polls and legacy floating polls.
    field(:time_zone, :string)
    # set: every viewer starts in this zone; null: each viewer's own zone.
    field(:display_time_zone, :string)
    # Legacy time polls whose options are wall times stored as UTC; temporary,
    # dropped once none remain.
    field(:floating, :boolean, default: false)
    field(:status, Ecto.Enum, values: [:open, :closed, :scheduled, :canceled], default: :open)
    field(:closed_reason, Ecto.Enum, values: [:auto, :manual])
    field(:kind, Ecto.Enum, values: [:date, :time], default: :date)
    field(:deleted, :boolean, default: false)
    field(:deleted_at, Rallly.PrismaDateTime)
    field(:event_id, :string)
    field(:hide_participants, :boolean, default: false)
    # Superseded by resultsVisibility and written alongside it until the code
    # that reads only this column is gone. Always true unless results are
    # always visible, so read the pair through getResultsVisibility.
    field(:hide_scores, :boolean, default: false)
    field(:results_visibility, Ecto.Enum, values: [:always, :afterResponse, :never], default: :always)
    field(:disable_comments, :boolean, default: true)
    field(:require_participant_email, :boolean, default: false)
    # Whether participants may cast the tentative "if need be" vote. Positive
    # flag so a future vote-type expansion adds columns rather than inverting a
    # negative. Turning it off only blocks new tentative votes; existing ones
    # are kept and stay visible.
    field(:allow_tentative_votes, :boolean, default: true)
    field(:muted, :boolean, default: false)
    belongs_to(:user, Rallly.User, foreign_key: :user_id, type: :string)
    belongs_to(:scheduled_event, Rallly.ScheduledEvent, foreign_key: :scheduled_event_id, type: :string)
    belongs_to(:space, Rallly.Space, foreign_key: :space_id, type: :string)
    has_many(:options, Rallly.Option, foreign_key: :poll_id, references: :id)
    has_many(:participants, Rallly.Participant, foreign_key: :poll_id, references: :id)
    has_many(:comments, Rallly.Comment, foreign_key: :poll_id, references: :id)
    has_many(:votes, Rallly.Vote, foreign_key: :poll_id, references: :id)
    has_many(:invites, Rallly.PollInvite, foreign_key: :poll_id, references: :id)
    has_many(:activities, Rallly.PollActivity, foreign_key: :poll_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end