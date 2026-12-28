defmodule Formbricks.SurveyInvite do
  @moduledoc """
  One entry to a link survey that is answered once (`GLOSSARY.md`, "Survey invite"; ADRs 0091, 0092).
  Its link carries a random token and nothing else.

  The `survey_invite_status` trigger writes `status` from the timestamps on every insert and update, in
  the statement that changes them (ADR 0115), so no writer sets it, the previous release's pods included.
  The same trigger gives an invite inserted without a distribution its survey's Survey link.

  @property tokenHash - SHA-256 of the token, what an open finds the invite by
  @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
  @property embeddedData - the invite's Embedded Data, keyed by field name
  @property externalReference - the caller's own ID for the occasion; at most one invite per survey
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          token_hash: String.t(),
          token_encrypted: String.t(),
          embedded_data: map() | list() | String.t() | number() | boolean(),
          external_reference: String.t() | nil,
          expires_at: DateTime.t() | nil,
          opened_at: DateTime.t() | nil,
          started_at: DateTime.t() | nil,
          completed_at: DateTime.t() | nil,
          revoked_at: DateTime.t() | nil,
          status: atom(),
          source: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          survey: Formbricks.Survey.t() | nil,
          workspace: Formbricks.Workspace.t() | nil,
          contact: Formbricks.Contact.t() | nil,
          workflow: Formbricks.Workflow.t() | nil,
          distribution: Formbricks.Distribution.t() | nil,
          response: Formbricks.Response.t() | nil
        }

  schema "SurveyInvite" do
    field(:id, :string, primary_key: true)
    field(:token_hash, :string, source: :tokenHash)
    field(:token_encrypted, :string, source: :tokenEncrypted)
    # [SurveyInviteEmbeddedData]
    field(:embedded_data, Formbricks.PrismaJson, default: %{}, source: :embeddedData)
    field(:external_reference, :string, source: :externalReference)
    field(:expires_at, Formbricks.PrismaDateTime, source: :expiresAt)
    field(:opened_at, Formbricks.PrismaDateTime, source: :openedAt)
    field(:started_at, Formbricks.PrismaDateTime, source: :startedAt)
    field(:completed_at, Formbricks.PrismaDateTime, source: :completedAt)
    field(:revoked_at, Formbricks.PrismaDateTime, source: :revokedAt)
    field(:status, Ecto.Enum, values: [:created, :opened, :started, :completed, :revoked], default: :created)
    field(:source, Ecto.Enum, values: [:api, :workflow])
    field(:survey_id, :string, source: :surveyId)
    field(:workspace_id, :string, source: :workspaceId)
    field(:contact_id, :string, source: :contactId)
    field(:workflow_id, :string, source: :workflowId)
    field(:distribution_id, :string, source: :distributionId)
    belongs_to(:survey, Formbricks.Survey, foreign_key: :survey_id, define_field: false, type: :string)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
    belongs_to(:contact, Formbricks.Contact, foreign_key: :contact_id, define_field: false, type: :string)
    belongs_to(:workflow, Formbricks.Workflow, foreign_key: :workflow_id, define_field: false, type: :string)
    # The Link the invite belongs to (ADR 0116). Nullable for this release only: the previous release's
    # pods insert invites without one, and the trigger gives them the Survey link.
    belongs_to(:distribution, Formbricks.Distribution, foreign_key: :distribution_id, define_field: false, type: :string)
    has_one(:response, Formbricks.Response, foreign_key: :invite_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end