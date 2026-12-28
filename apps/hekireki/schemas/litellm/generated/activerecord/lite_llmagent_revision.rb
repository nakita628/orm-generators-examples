class LiteLLMAgentRevision < ApplicationRecord
  self.table_name = "LiteLLM_AgentRevision"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { SecureRandom.uuid }
  attribute :resource_type, default: "agent"

  validates :resource_type, uniqueness: { scope: %i[resource_id version], conditions: -> { where.not(version: nil) } }
  validates :resource_id, presence: true
  validates :kind, presence: true
  validates :status, presence: true
  validates :created_by, presence: true
  validates :note, length: { maximum: 2000 }
end
