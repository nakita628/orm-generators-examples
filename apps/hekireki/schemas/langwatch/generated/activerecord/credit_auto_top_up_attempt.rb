# One auto top-up charge (ADR-253); its id is the Stripe idempotency key of every call it makes.
#
# status:: "claimed" (not yet sent), "charging", "paid", "needs_confirmation", "declined" or "voided".
# confirmUrl:: The invoice's page, where the cardholder confirms a payment the bank asked about.
class CreditAutoTopUpAttempt < ApplicationRecord
  self.table_name = "CreditAutoTopUpAttempt"

  attribute :status, default: "charging"
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :agreementId, presence: true
  validates :organizationId, presence: true
  validates :amountUsdCents, presence: true
  validates :chargedAmountMinor, presence: true
  validates :chargedCurrency, presence: true
  validates :stripeInvoiceId, uniqueness: { allow_nil: true }
  validates :startedAt, presence: true
end
