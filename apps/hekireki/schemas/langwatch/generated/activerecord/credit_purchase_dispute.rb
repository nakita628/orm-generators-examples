# One Stripe dispute on a credits purchase's payment (ADR-250 decision 18): each stamped once,
# at our clock. The purchase pays for nothing while any of its disputes is open.
#
# stripeDisputeId:: Stripe's dispute id (dp_...).
# disputedAt:: When we recorded the chargeback, or the win when its opening was never seen.
# keptAt:: When we recorded the win; null while the dispute stops the credit.
class CreditPurchaseDispute < ApplicationRecord
  self.table_name = "CreditPurchaseDispute"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :organizationId, presence: true
  validates :creditPurchaseId, presence: true, uniqueness: { scope: :stripeDisputeId }
  validates :stripePaymentIntentId, presence: true
  validates :stripeDisputeId, presence: true
  validates :disputedAt, presence: true
end
