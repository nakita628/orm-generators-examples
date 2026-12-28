# Represents a quota configuration for a survey.
# Defines response limits and conditions for quota management.
#
# @property id - Unique identifier for the quota
# @property survey - The survey this quota belongs to
# @property name - Display name for the quota
# @property limit - Maximum number of responses allowed
# @property conditions - JSON object containing quota conditions
# @property action - Action to take when quota is reached
# @property endingCardId - Optional ending card to show when quota is reached
#
# logic:: [SurveyQuotaLogic]
# screenedInCount:: The quota's screened-in links whose response counts (`countPartialSubmissions`, or a finished response),
#   maintained on screening and setting changes. Enforcement still counts live links (ENG-3784).
class SurveyQuota < ApplicationRecord
  self.table_name = "SurveyQuota"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :logic, default: -> { JSON.parse("{}") }
  attribute :countPartialSubmissions, default: false
  attribute :screenedInCount, default: 0

  enum :action, { end_survey: "endSurvey", continue_survey: "continueSurvey" }, validate: true

  validates :name, presence: true, uniqueness: { scope: :surveyId }
  validates :limit, presence: true

  belongs_to :survey, foreign_key: "surveyId", inverse_of: :quotas
  has_many :quota_links, class_name: "ResponseQuotaLink", foreign_key: "quotaId", inverse_of: :quota,
                         dependent: :destroy
end
