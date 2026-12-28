defmodule LangWatch.SignUpCard do
  @moduledoc """
  One person's card in #new-signups (ADR-228): the state it is drawn from, each event's personal
  details, and its Slack message. Found by its inbox; swept at 90 days. Erasure tombstones the
  row (no address, details or state left); what stays in Slack follows ADR-228's own cleanup
  rules, not this row's. Platform-wide. Owned by the organization module.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          card_key: String.t(),
          inbox: String.t(),
          email: String.t(),
          details: map() | list() | String.t() | number() | boolean(),
          state: map() | list() | String.t() | number() | boolean() | nil,
          verdict: String.t() | nil,
          announcement: String.t() | nil,
          user_ids: [String.t()],
          posted_line_keys: [String.t()],
          scrubbed_line_keys: [String.t()],
          scrubs: integer(),
          pending_line_key: String.t() | nil,
          slack_channel: String.t() | nil,
          slack_ts: String.t() | nil,
          erased_at: DateTime.t() | nil,
          announced_at: DateTime.t() | nil,
          unsent: map() | list() | String.t() | number() | boolean() | nil,
          erased_post: map() | list() | String.t() | number() | boolean() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "SignUpCard" do
    # A random id, the card's aggregate id in the event log: nothing links it to a person once
    # this row is erased.
    field(:card_key, :string, primary_key: true, source: :cardKey)
    # The inbox the card is found by (`cardInboxOf`): every alias of one inbox shares it.
    field(:inbox, :string)
    # The first address seen for this inbox.
    field(:email, :string)
    # Each event's personal details (address, company and organisation names), by event key.
    field(:details, LangWatch.PrismaJson, default: %{})
    # The card lane's fold: verdict, chips, thread lines, applied keys, announcement. Null until then.
    field(:state, LangWatch.PrismaJson)
    # The verdict word, beside the state, for the flood count and the digest.
    field(:verdict, :string)
    # null not shown yet, `held` for the flood digest, `digest`, or `card` shown.
    field(:announcement, :string)
    # Live card: every account linked to its inbox. Tombstone or account marker: the accounts it
    # refuses (ADR-228 v4 bot review).
    field(:user_ids, {:array, :string}, source: :userIds)
    # Event keys whose thread line Slack has.
    field(:posted_line_keys, {:array, :string}, source: :postedLineKeys)
    # Line keys of an erased account scrubbed from a live card, for its lane to delete in Slack.
    field(:scrubbed_line_keys, {:array, :string}, source: :scrubbedLineKeys)
    # Counts scrubs of an erased account: a lane's save from before one fails and is retried.
    field(:scrubs, :integer, default: 0)
    # The line being posted when a run stopped; looked up in the thread before it is posted again.
    field(:pending_line_key, :string, source: :pendingLineKey)
    field(:slack_channel, :string, source: :slackChannel)
    field(:slack_ts, :string, source: :slackTs)
    # Set when the person was erased: the row is a tombstone (no address, no details) that stops a
    # late event recreating the card, until the 90-day sweep.
    field(:erased_at, LangWatch.PrismaDateTime, source: :erasedAt)
    # When the card last turned shown or held; the flood counts refusals by it.
    field(:announced_at, LangWatch.PrismaDateTime, source: :announcedAt)
    # Events whose send failed in their request, by event key: the digest run sends them again.
    field(:unsent, LangWatch.PrismaJson)
    # On a tombstone: the message key and attempt time of a post whose id was never saved, so a
    # retried lane can find that message and delete it.
    field(:erased_post, LangWatch.PrismaJson, source: :erasedPost)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end