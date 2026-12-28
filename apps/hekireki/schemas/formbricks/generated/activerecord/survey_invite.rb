# One entry to a link survey that is answered once (`GLOSSARY.md`, "Survey invite"; ADRs 0091, 0092).
# Its link carries a random token and nothing else.
#
# The `survey_invite_status` trigger writes `status` from the timestamps on every insert and update, in
# the statement that changes them (ADR 0115), so no writer sets it, the previous release's pods included.
# The same trigger gives an invite inserted without a distribution its survey's Survey link.
#
# @property tokenHash - SHA-256 of the token, what an open finds the invite by
# @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
# @property embeddedData - the invite's Embedded Data, keyed by field name
# @property externalReference - the caller's own ID for the occasion; at most one invite per survey
#
# embeddedData:: [SurveyInviteEmbeddedData]
# distribution:: The Link the invite belongs to (ADR 0116). Nullable for this release only: the previous release's
#   pods insert invites without one, and the trigger gives them the Survey link.
class SurveyInvite < ApplicationRecord
  self.table_name = "SurveyInvite"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid2.call }
  attribute :embeddedData, default: -> { JSON.parse("{}") }

  enum :status, { created: "created", opened: "opened", started: "started", completed: "completed", revoked: "revoked" },
       default: :created, validate: true
  enum :source, { api: "api", workflow: "workflow" }, validate: true

  validates :tokenHash, presence: true, uniqueness: true
  validates :tokenEncrypted, presence: true
  validates :externalReference, uniqueness: { scope: :surveyId, allow_nil: true }

  belongs_to :survey, foreign_key: "surveyId", inverse_of: :survey_invites
  belongs_to :workspace, foreign_key: "workspaceId", inverse_of: :survey_invites
  belongs_to :contact, foreign_key: "contactId", optional: true, inverse_of: :survey_invites
  belongs_to :workflow, foreign_key: "workflowId", optional: true, inverse_of: :survey_invites
  belongs_to :distribution, foreign_key: "distributionId", optional: true, inverse_of: :invites
  has_one :response, foreign_key: "inviteId", inverse_of: :invite, dependent: :destroy
end
