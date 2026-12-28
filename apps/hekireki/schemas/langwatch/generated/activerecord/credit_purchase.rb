# One prepaid credits purchase (ADR-250): a one-off Stripe Checkout payment, spent first on
# billable Strict PII checks for 12 months. Billing owns it. Amounts are whole US cents.
#
# amountUsdCents:: The credit bought, in US cents, whatever currency the card was charged in.
# chargedAmountMinor:: What the card was charged before VAT, in the minor unit of `chargedCurrency` (the same number in EUR as in USD).
# chargedCurrency:: "USD" or "EUR".
# stripeCheckoutSessionId:: One purchase per paid checkout: a replayed webhook finds this row.
# purchasedAt:: When our webhook recorded the paid checkout, never Stripe's event time.
# expiresAt:: purchasedAt plus 12 calendar months.
# state:: "paid", "disputed", "kept" (a dispute we won) or "refunded_by_stripe".
# depletionNoticeSentAt:: When "Your credits ran out" went out for this, the newest purchase.
class CreditPurchase < ApplicationRecord
  self.table_name = "CreditPurchase"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  attribute :state, default: "paid"
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :organizationId, presence: true
  validates :amountUsdCents, presence: true
  validates :chargedAmountMinor, presence: true
  validates :chargedCurrency, presence: true
  validates :stripeCheckoutSessionId, presence: true, uniqueness: true
  validates :purchasedAt, presence: true
  validates :expiresAt, presence: true
end
