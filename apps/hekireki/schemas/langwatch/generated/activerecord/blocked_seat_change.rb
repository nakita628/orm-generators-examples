# A seat change billing refused because the organization held two live subscriptions,
# kept until the admin who tried is told once that billing works again.
#
# attempt:: What was tried: { kind: "role_change", memberName, role } or { kind: "seat_purchase", seats }.
# seats:: The seats the change needs beyond the plan's current ones.
# notifiedAt:: When the admin was emailed; null while the change still waits.
class BlockedSeatChange < ApplicationRecord
  self.table_name = "BlockedSeatChange"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  alias_attribute :created_at, :createdAt

  validates :organizationId, presence: true
  validates :userId, presence: true
  validates :attempt, exclusion: { in: [ nil ] }
  validates :seats, presence: true
end
