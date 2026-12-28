# A survey's one preview link (`GLOSSARY.md`, "Preview link"; ADR 0120). The row is made the first time the
# link is turned on; a survey without one has its link off. A table of its own, so no read, copy or export
# of a survey carries the token.
#
# @property enabled - Whether the link is on. Turning it off keeps the token for the next time
# @property tokenHash - SHA-256 of the token, what an open finds the survey by
# @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
class SurveyPreviewLink < ApplicationRecord
  self.table_name = "SurveyPreviewLink"
  self.primary_key = "surveyId"

  validates :enabled, inclusion: { in: [ true, false ] }
  validates :tokenHash, presence: true, uniqueness: true
  validates :tokenEncrypted, presence: true

  belongs_to :survey, foreign_key: "surveyId", inverse_of: :preview_link
end
