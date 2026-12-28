# A member collaborating on a survey by name, capped by their own workspace access (ADR-0117).
#
# The `survey_collaborator_route_*` triggers remove the row when the member loses their last route to the
# workspace, and refuse one for a member without a route (ADR-0118).
class SurveyUserCollaborator < ApplicationRecord
  self.table_name = "SurveyUserCollaborator"
  self.primary_key = %w[surveyId userId]

  enum :permission, { read: "read", write: "write" }, default: :read, validate: true

  belongs_to :survey, foreign_key: [ :surveyId, :workspaceId ], primary_key: [ :id, :workspaceId ],
                      inverse_of: :user_collaborators
  belongs_to :user, foreign_key: "userId", inverse_of: :survey_collaborations
end
