class AutomationOptOut < ApplicationRecord
  self.table_name = "AutomationOptOut"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  alias_attribute :created_at, :createdAt

  validates :platform, presence: true, uniqueness: { scope: [ :accountId, :senderId ] }
  validates :accountId, presence: true
  validates :senderId, presence: true
end
