# Durable delivery metadata, owned by the dataset. Failure never pauses classification.
class TaxonomyContextDelivery < ApplicationRecord
  self.table_name = "TaxonomyContextDelivery"
  self.primary_key = "feedbackDirectoryId"

  attribute :desiredVersion, default: 1
  attribute :appliedVersion, default: 0
  attribute :attempts, default: 0
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :desiredGraphId, presence: true
  validates :desiredGraphRevision, presence: true

  belongs_to :feedback_directory, foreign_key: "feedbackDirectoryId", inverse_of: :taxonomy_context_delivery
end
