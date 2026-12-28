# A team collaborating on a survey (ADR-0117). The stored level is kept as chosen and capped by the team's
# own workspace access when it is checked, so a team whose access is lowered and raised again gets it back.
#
# The row references the team's access to the workspace, so losing that access removes it for good
# (ADR-0118).
class SurveyTeamCollaborator < ApplicationRecord
  self.table_name = "SurveyTeamCollaborator"
  self.primary_key = %w[surveyId teamId]

  enum :permission, { read: "read", write: "write" }, default: :read, validate: true

  belongs_to :survey, foreign_key: [ :surveyId, :workspaceId ], primary_key: [ :id, :workspaceId ],
                      inverse_of: :team_collaborators
  belongs_to :workspace_team, foreign_key: [ :workspaceId, :teamId ], inverse_of: :survey_collaborators
end
