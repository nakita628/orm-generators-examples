# One "your credits payment did not go through" email per failed credits checkout (ADR-250
# decision 14): claimed before sending, so a redelivered webhook sends nothing.
#
# claimedAt:: When the email was claimed, just before it was sent.
class CreditPaymentFailureNotice < ApplicationRecord
  self.table_name = "CreditPaymentFailureNotice"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  alias_attribute :created_at, :createdAt

  validates :organizationId, presence: true
  validates :stripeCheckoutSessionId, presence: true, uniqueness: true
  validates :claimedAt, presence: true
end
