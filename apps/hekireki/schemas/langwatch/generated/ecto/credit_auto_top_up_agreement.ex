defmodule LangWatch.CreditAutoTopUpAgreement do
  @moduledoc """
  An organisation's agreement to auto top-up of prepaid credits (ADR-253), kept for good: a new
  agreement ends the one before as replaced, and no row is deleted (Visa stored credentials).
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          status: String.t(),
          amount_usd_cents: integer(),
          charged_amount_minor: integer(),
          charged_currency: String.t(),
          threshold_usd_cents: integer(),
          monthly_limit_usd_cents: integer(),
          stripe_customer_id: String.t(),
          stripe_payment_method_id: String.t(),
          card_brand: String.t(),
          card_last4: String.t(),
          terms_version: String.t(),
          terms_text: String.t(),
          agreed_by_user_id: String.t() | nil,
          agreed_at: DateTime.t(),
          stripe_checkout_session_id: String.t(),
          in_flight_attempt_id: String.t() | nil,
          paused_at: DateTime.t() | nil,
          confirm_mail_pending: boolean(),
          limit_notice_month: String.t() | nil,
          ended_at: DateTime.t() | nil,
          end_reason: String.t() | nil,
          ended_by_user_id: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "CreditAutoTopUpAgreement" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    # "on", "paused" (a top-up waits for the cardholder) or "ended".
    field(:status, :string, default: "on")
    # The credit each top-up adds, in US cents: the purchase's amount.
    field(:amount_usd_cents, :integer, source: :amountUsdCents)
    # What each top-up charges before tax, in the minor unit of `chargedCurrency`.
    field(:charged_amount_minor, :integer, source: :chargedAmountMinor)
    field(:charged_currency, :string, source: :chargedCurrency)
    field(:threshold_usd_cents, :integer, source: :thresholdUsdCents)
    field(:monthly_limit_usd_cents, :integer, source: :monthlyLimitUsdCents)
    field(:stripe_customer_id, :string, source: :stripeCustomerId)
    # The card saved at the checkout that turned it on.
    field(:stripe_payment_method_id, :string, source: :stripePaymentMethodId)
    field(:card_brand, :string, source: :cardBrand)
    field(:card_last4, :string, source: :cardLast4)
    field(:terms_version, :string, source: :termsVersion)
    # The exact wording shown beside the box and above Pay.
    field(:terms_text, :string, source: :termsText)
    field(:agreed_by_user_id, :string, source: :agreedByUserId)
    field(:agreed_at, LangWatch.PrismaDateTime, source: :agreedAt)
    # The paid checkout that turned it on: a replayed webhook finds this row.
    field(:stripe_checkout_session_id, :string, source: :stripeCheckoutSessionId)
    # The one top-up charging now, claimed by a conditional write.
    field(:in_flight_attempt_id, :string, source: :inFlightAttemptId)
    field(:paused_at, LangWatch.PrismaDateTime, source: :pausedAt)
    # The pause's "confirm this payment" email is still to be sent; the sweep sends it again.
    field(:confirm_mail_pending, :boolean, default: false, source: :confirmMailPending)
    # The UTC month ("2026-12") the "monthly limit reached" email went out for.
    field(:limit_notice_month, :string, source: :limitNoticeMonth)
    field(:ended_at, LangWatch.PrismaDateTime, source: :endedAt)
    # "turned_off", "declined", "not_confirmed", "not_chargeable", "disputed", "refunded" or "replaced".
    field(:end_reason, :string, source: :endReason)
    field(:ended_by_user_id, :string, source: :endedByUserId)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end