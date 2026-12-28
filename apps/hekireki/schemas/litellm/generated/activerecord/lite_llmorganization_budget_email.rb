class LiteLLMOrganizationBudgetEmail < ApplicationRecord
  self.table_name = "LiteLLM_OrganizationBudgetEmail"
  self.primary_key = %w[organization_id period percentage]

  attribute :pending, default: -> { [] }
  attribute :attempt, default: 0

  validates :spend, presence: true
  validates :max_budget, presence: true

  belongs_to :organization, class_name: "LiteLLMOrganizationTable", inverse_of: :threshold_emails
end
