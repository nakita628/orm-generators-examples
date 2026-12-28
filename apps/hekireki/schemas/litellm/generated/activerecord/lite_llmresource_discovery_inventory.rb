class LiteLLMResourceDiscoveryInventory < ApplicationRecord
  self.table_name = "LiteLLM_ResourceDiscoveryInventory"
  self.primary_key = %w[source_id resource_type external_id]

  validates :name, presence: true
  validates :first_seen, presence: true
  validates :last_seen, presence: true

  belongs_to :source, class_name: "LiteLLMResourceDiscoverySource", inverse_of: :inventory
end
