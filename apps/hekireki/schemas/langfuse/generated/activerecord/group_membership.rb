class GroupMembership < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :group_id, uniqueness: { scope: :org_membership_id }

  belongs_to :group, inverse_of: :members
  belongs_to :organization_membership, foreign_key: "org_membership_id", inverse_of: :group_memberships
end
