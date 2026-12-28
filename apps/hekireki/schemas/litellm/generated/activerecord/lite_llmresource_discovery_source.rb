class LiteLLMResourceDiscoverySource < ApplicationRecord
  self.table_name = "LiteLLM_ResourceDiscoverySource"
  self.primary_key = "source_id"

  attribute :revision, default: 1
  attribute :inventory_revision, default: 0
  attribute :crashes, default: 0
  attribute :failures, default: 0
  attribute :state, default: "active"

  validates :name, presence: true
  validates :credential_name, presence: true
  validates :scope, presence: true
  validates :provider, presence: true
  validates :resource_type, presence: true
  validates :interval_seconds, presence: true
  validates :due, presence: true

  has_many :inventory, class_name: "LiteLLMResourceDiscoveryInventory", foreign_key: "source_id", inverse_of: :source,
                       dependent: :restrict_with_error
end
