class LiteLLMProviderDailyBilledSpend < ApplicationRecord
  self.table_name = "LiteLLM_ProviderDailyBilledSpend"
  self.primary_key = %w[provider date]

  validates :billed_spend, presence: true
  validates :scope, presence: true
end
