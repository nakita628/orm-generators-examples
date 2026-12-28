class LiteLLMArtifactPageTable < ApplicationRecord
  self.table_name = "LiteLLM_ArtifactPageTable"
  self.primary_key = "artifact_id"

  validates :html, presence: true

  belongs_to :artifact, class_name: "LiteLLMArtifactTable", inverse_of: :pages
end
