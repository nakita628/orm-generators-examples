class LiteLLMRole < ApplicationRecord
  self.table_name = "LiteLLM_Role"
  self.primary_key = "role_id"
  self.implicit_order_column = "created_at"

  attribute :role_id, default: -> { SecureRandom.uuid }
  attribute :description, default: ""
  attribute :permissions, default: -> { [] }
  attribute :version, default: 1

  validates :name, presence: true, uniqueness: true
  validates :created_by, presence: true
  validates :updated_by, presence: true
end
