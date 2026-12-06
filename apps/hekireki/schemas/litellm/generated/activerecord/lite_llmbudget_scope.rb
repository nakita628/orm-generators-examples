class LiteLLMBudgetScope < ApplicationRecord
  self.table_name = "LiteLLM_BudgetScope"
  self.primary_key = "scope_id"
  self.implicit_order_column = "created_at"

  attribute :scope_id, default: -> { SecureRandom.uuid }
  attribute :group_by, default: -> { [] }

  validates :anchor_type, presence: true
  validates :anchor_id, presence: true
  validates :match, exclusion: { in: [ nil ] }
  validates :created_by, presence: true
  validates :updated_by, presence: true

  belongs_to :budget, class_name: "LiteLLMBudgetTable", inverse_of: :scopes
end
