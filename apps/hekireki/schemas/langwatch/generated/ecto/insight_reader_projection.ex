defmodule LangWatch.InsightReaderProjection do
  @moduledoc """
  One reader's own state on one insight (seen, done, kept, postponed, acted), folded from the
  same stream: a personal insight's owner, or each member reading a team insight.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          insight_id: String.t(),
          user_id: String.t(),
          seen_at: float() | nil,
          archived_at: float() | nil,
          kept_at: float() | nil,
          postponed_until: float() | nil,
          postponed_at: float() | nil,
          acted_at: float() | nil,
          action_kind: String.t() | nil,
          action_id: String.t() | nil,
          created_at: float(),
          updated_at: float(),
          occurred_at: float(),
          accepted_at: float(),
          last_event_id: String.t(),
          projection_version: String.t()
        }

  schema "InsightReaderProjection" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:insight_id, :string, source: :insightId)
    field(:user_id, :string, source: :userId)
    field(:seen_at, :float, source: :seenAt)
    field(:archived_at, :float, source: :archivedAt)
    field(:kept_at, :float, source: :keptAt)
    # Out of the reader's Inbox until then; NULL when not postponed.
    field(:postponed_until, :float, source: :postponedUntil)
    # When they postponed it; NULL when not postponed.
    field(:postponed_at, :float, source: :postponedAt)
    # Their last press or comment on the card: when, action | comment, and the action a
    # press named (NULL for a comment). NULL until they made one.
    field(:acted_at, :float, source: :actedAt)
    field(:action_kind, :string, source: :actionKind)
    field(:action_id, :string, source: :actionId)
    field(:created_at, :float, source: :createdAt)
    field(:updated_at, :float, source: :updatedAt)
    field(:occurred_at, :float, source: :occurredAt)
    field(:accepted_at, :float, source: :acceptedAt)
    field(:last_event_id, :string, source: :lastEventId)
    field(:projection_version, :string, source: :projectionVersion)
  end
end