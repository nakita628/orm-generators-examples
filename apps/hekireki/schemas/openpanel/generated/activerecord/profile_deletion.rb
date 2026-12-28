class ProfileDeletion < ApplicationRecord
  attribute :sessionIds, default: -> { [] }
  attribute :attempts, default: 0
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  enum :status, { pending: "pending", hidden: "hidden", done: "done" }, default: :pending, validate: true

  belongs_to :project, foreign_key: "projectId", inverse_of: :profile_deletions
end
