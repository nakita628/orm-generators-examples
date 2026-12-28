# An organisation's agreement to auto top-up of prepaid credits (ADR-253), kept for good: a new
# agreement ends the one before as replaced, and no row is deleted (Visa stored credentials).
#
# status:: "on", "paused" (a top-up waits for the cardholder) or "ended".
# amountUsdCents:: The credit each top-up adds, in US cents: the purchase's amount.
# chargedAmountMinor:: What each top-up charges before tax, in the minor unit of `chargedCurrency`.
# stripePaymentMethodId:: The card saved at the checkout that turned it on.
# termsText:: The exact wording shown beside the box and above Pay.
# stripeCheckoutSessionId:: The paid checkout that turned it on: a replayed webhook finds this row.
# inFlightAttemptId:: The one top-up charging now, claimed by a conditional write.
# confirmMailPending:: The pause's "confirm this payment" email is still to be sent; the sweep sends it again.
# limitNoticeMonth:: The UTC month ("2026-12") the "monthly limit reached" email went out for.
# endReason:: "turned_off", "declined", "not_confirmed", "not_chargeable", "disputed", "refunded" or "replaced".
class CreditAutoTopUpAgreement < ApplicationRecord
  self.table_name = "CreditAutoTopUpAgreement"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  attribute :status, default: "on"
  attribute :confirmMailPending, default: false
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :organizationId, presence: true
  validates :amountUsdCents, presence: true
  validates :chargedAmountMinor, presence: true
  validates :chargedCurrency, presence: true
  validates :thresholdUsdCents, presence: true
  validates :monthlyLimitUsdCents, presence: true
  validates :stripeCustomerId, presence: true
  validates :stripePaymentMethodId, presence: true
  validates :cardBrand, presence: true
  validates :cardLast4, presence: true
  validates :termsVersion, presence: true
  validates :termsText, presence: true
  validates :agreedAt, presence: true
  validates :stripeCheckoutSessionId, presence: true, uniqueness: true
end
