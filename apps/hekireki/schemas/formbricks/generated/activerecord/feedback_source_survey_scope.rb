# Question selection for one survey, retained when it has no eligible elements.
# Reconciliation reads this scope. FeedbackSource.elementScope is a summary for legacy readers.
class FeedbackSourceSurveyScope < ApplicationRecord
  self.table_name = "FeedbackSourceSurveyScope"
  self.primary_key = %w[workspaceId feedback_source_id surveyId]

  enum :elementScope, { all: "all", specific: "specific" }, default: :specific, prefix: true, validate: true

  belongs_to :feedback_source, foreign_key: [ :feedback_source_id, :workspaceId ], primary_key: [ :id, :workspaceId ],
                               inverse_of: :survey_scopes
  belongs_to :survey, foreign_key: [ :surveyId, :workspaceId ], primary_key: [ :id, :workspaceId ],
                      inverse_of: :feedback_source_scopes
end
