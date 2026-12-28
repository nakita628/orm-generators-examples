# PII redaction model usage per UTC day, organization, use ("trace_masking", "evaluator") and
# outcome, owned by data-privacy: batches, texts, characters, model calls and held repeats.
# The free columns sum its unpriced calls: billable characters, and what they cost LangWatch.
class PiiRedactionDailyUsage < ApplicationRecord
  self.table_name = "PiiRedactionDailyUsage"
  self.primary_key = %w[day organizationId use outcome]

  attribute :batches, default: 0
  attribute :texts, default: 0
  attribute :characters, default: 0
  attribute :calls, default: 0
  attribute :heldTexts, default: 0
  attribute :heldCalls, default: 0
  attribute :oversizedBatches, default: 0
  attribute :freeCharacters, default: 0
  attribute :freeCostNanoUsd, default: 0
  alias_attribute :updated_at, :updatedAt
end
