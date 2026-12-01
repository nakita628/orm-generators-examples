# Ingestion batches refused for the plan limit, one row per project and UTC day, owned by trace.
class TracePlanLimitRefusal < ApplicationRecord
  self.table_name = "TracePlanLimitRefusal"
  self.primary_key = %w[projectId day]

  attribute :refusals, default: 0
  alias_attribute :updated_at, :updatedAt
end
