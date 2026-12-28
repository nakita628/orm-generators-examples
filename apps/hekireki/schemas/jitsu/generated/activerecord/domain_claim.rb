class DomainClaim < ApplicationRecord
  self.table_name = "DomainClaim"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  attribute :status, default: "pending"
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :workspaceId, presence: true, uniqueness: { scope: :domain }
  validates :domain, presence: true
end
