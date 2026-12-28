class LiteLLMArtifactTable < ApplicationRecord
  self.table_name = "LiteLLM_ArtifactTable"
  self.primary_key = "artifact_id"
  self.implicit_order_column = "created_at"

  attribute :artifact_id, default: -> { SecureRandom.uuid }
  attribute :visibility, default: "private"
  attribute :format, default: "html"

  validates :title, presence: true

  belongs_to :owner, class_name: "LiteLLMUserTable", foreign_key: "user_id", inverse_of: :artifacts
  belongs_to :team, class_name: "LiteLLMTeamTable", optional: true, inverse_of: :artifacts
  has_many :shares, class_name: "LiteLLMArtifactShareTable", foreign_key: "artifact_id", inverse_of: :artifact,
                    dependent: :destroy
  has_many :pages, class_name: "LiteLLMArtifactPageTable", foreign_key: "artifact_id", inverse_of: :artifact,
                   dependent: :destroy
  has_many :comments, class_name: "LiteLLMArtifactCommentTable", foreign_key: "artifact_id", inverse_of: :artifact,
                      dependent: :destroy
end
