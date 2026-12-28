class LiteLLMArtifactShareTable < ApplicationRecord
  self.table_name = "LiteLLM_ArtifactShareTable"
  self.primary_key = %w[artifact_id user_id]

  belongs_to :artifact, class_name: "LiteLLMArtifactTable", inverse_of: :shares
  belongs_to :user, class_name: "LiteLLMUserTable", inverse_of: :artifact_shares
end
