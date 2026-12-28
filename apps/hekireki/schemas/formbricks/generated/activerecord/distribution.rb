# One way a link survey is shared, with its own link (`/s/{id}`, ADR 0114), settings and numbers.
#
# Every link survey has exactly one Survey link (`isSurveyLink`), which keeps the address `/s/{surveyId}`
# and can't be archived or deleted. The `distribution_survey_link` trigger on "Survey" creates it when a
# link survey is inserted or switched to link, and copies the survey's link settings onto it whenever they
# change, so every writer (the app, seeds, the previous release's pods) keeps it in step. At most one per
# survey is enforced by the partial unique index "Distribution_surveyId_survey_link_key" (migration only:
# `@@unique` has no `where`).
#
# @property access - "Only people with an invite" replaces the survey's `singleUse.enabled`
# @property pin - stored as the survey's was: four digits, plain text, never sent to the browser
# @property slug - the pretty URL, unique instance-wide
# @property config - type-specific settings
#
# recaptcha:: [SurveyRecaptcha]
# metadata:: [SurveyLinkMetadata]
class Distribution < ApplicationRecord
  self.table_name = "Distribution"
  self.inheritance_column = nil
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid2.call }
  attribute :isSurveyLink, default: false
  attribute :isVerifyEmailEnabled, default: false
  attribute :recaptcha, default: -> { JSON.parse("{\"enabled\": false, \"threshold\":0.1}") }
  attribute :metadata, default: -> { JSON.parse("{}") }
  attribute :config, default: -> { JSON.parse("{}") }

  enum :type, { link: "link", qr_code: "qr_code", social_post: "social_post", website_embed: "website_embed", email_embed: "email_embed" },
       validate: true
  enum :status, { draft: "draft", active: "active", paused: "paused", archived: "archived" }, default: :draft,
                                                                                              validate: true
  enum :access, { anyone: "anyone", invite_only: "invite_only" }, default: :anyone, validate: true

  validates :name, presence: true
  validates :slug, uniqueness: { allow_nil: true }

  belongs_to :survey, foreign_key: [ :surveyId, :workspaceId ], primary_key: [ :id, :workspaceId ],
                      inverse_of: :distributions
  belongs_to :workspace, foreign_key: "workspaceId", inverse_of: :distributions
  has_many :responses, foreign_key: "distributionId", inverse_of: :distribution, dependent: :restrict_with_error
  has_many :displays, foreign_key: "distributionId", inverse_of: :distribution, dependent: :nullify
  has_many :invites, class_name: "SurveyInvite", foreign_key: "distributionId", inverse_of: :distribution,
                     dependent: :destroy
end
