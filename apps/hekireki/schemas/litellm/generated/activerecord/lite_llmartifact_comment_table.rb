class LiteLLMArtifactCommentTable < ApplicationRecord
  self.table_name = "LiteLLM_ArtifactCommentTable"
  self.primary_key = %w[artifact_id comment_id]

  attribute :comment_id, default: -> { SecureRandom.uuid }
  attribute :resolved, default: false

  belongs_to :artifact, class_name: "LiteLLMArtifactTable", inverse_of: :comments
  belongs_to :author, class_name: "LiteLLMUserTable", foreign_key: "user_id", optional: true,
                      inverse_of: :artifact_comments
  belongs_to :parent, class_name: "LiteLLMArtifactCommentTable", foreign_key: %i[artifact_id parent_id], optional: true,
                      inverse_of: :replies
  has_many :replies, class_name: "LiteLLMArtifactCommentTable", foreign_key: %i[artifact_id parent_id],
                     inverse_of: :parent, dependent: :restrict_with_error
end
