defmodule LangWatch.CreditPurchase do
  @moduledoc """
  One prepaid credits purchase (ADR-250): a one-off Stripe Checkout payment, spent first on
  billable Strict PII checks for 12 months. Billing owns it. Amounts are whole US cents.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          amount_usd_cents: integer(),
          charged_amount_minor: integer(),
          charged_currency: String.t(),
          stripe_checkout_session_id: String.t(),
          stripe_payment_intent_id: String.t() | nil,
          stripe_invoice_id: String.t() | nil,
          purchased_by_user_id: String.t() | nil,
          purchased_at: DateTime.t(),
          expires_at: DateTime.t(),
          state: String.t(),
          disputed_at: DateTime.t() | nil,
          kept_at: DateTime.t() | nil,
          refunded_at: DateTime.t() | nil,
          depletion_notice_sent_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "CreditPurchase" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    # The credit bought, in US cents, whatever currency the card was charged in.
    field(:amount_usd_cents, :integer, source: :amountUsdCents)
    # What the card was charged before VAT, in the minor unit of `chargedCurrency` (the same number in EUR as in USD).
    field(:charged_amount_minor, :integer, source: :chargedAmountMinor)
    # "USD" or "EUR".
    field(:charged_currency, :string, source: :chargedCurrency)
    # One purchase per paid checkout: a replayed webhook finds this row.
    field(:stripe_checkout_session_id, :string, source: :stripeCheckoutSessionId)
    field(:stripe_payment_intent_id, :string, source: :stripePaymentIntentId)
    field(:stripe_invoice_id, :string, source: :stripeInvoiceId)
    field(:purchased_by_user_id, :string, source: :purchasedByUserId)
    # When our webhook recorded the paid checkout, never Stripe's event time.
    field(:purchased_at, LangWatch.PrismaDateTime, source: :purchasedAt)
    # purchasedAt plus 12 calendar months.
    field(:expires_at, LangWatch.PrismaDateTime, source: :expiresAt)
    # "paid", "disputed", "kept" (a dispute we won) or "refunded_by_stripe".
    field(:state, :string, default: "paid")
    field(:disputed_at, LangWatch.PrismaDateTime, source: :disputedAt)
    field(:kept_at, LangWatch.PrismaDateTime, source: :keptAt)
    field(:refunded_at, LangWatch.PrismaDateTime, source: :refundedAt)
    # When "Your credits ran out" went out for this, the newest purchase.
    field(:depletion_notice_sent_at, LangWatch.PrismaDateTime, source: :depletionNoticeSentAt)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end