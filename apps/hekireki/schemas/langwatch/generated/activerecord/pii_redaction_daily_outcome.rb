# Strict batches routed to the PII redaction model, per UTC day, organization and outcome, owned
# by data-privacy: "ok" or "held" when the model answered, else the reason it fell back to Presidio.
class PiiRedactionDailyOutcome < ApplicationRecord
  self.table_name = "PiiRedactionDailyOutcome"
  self.primary_key = %w[day organizationId outcome]

  attribute :batches, default: 0
  alias_attribute :updated_at, :updatedAt
end
