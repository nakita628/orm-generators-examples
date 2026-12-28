defmodule LangWatch.CreditAutoTopUpAttempt do
  @moduledoc """
  One auto top-up charge (ADR-253); its id is the Stripe idempotency key of every call it makes.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          agreement_id: String.t(),
          organization_id: String.t(),
          amount_usd_cents: integer(),
          charged_amount_minor: integer(),
          charged_currency: String.t(),
          status: String.t(),
          stripe_invoice_id: String.t() | nil,
          confirm_url: String.t() | nil,
          failure_code: String.t() | nil,
          started_at: DateTime.t(),
          settled_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "CreditAutoTopUpAttempt" do
    field(:id, :string, primary_key: true)
    field(:agreement_id, :string, source: :agreementId)
    field(:organization_id, :string, source: :organizationId)
    field(:amount_usd_cents, :integer, source: :amountUsdCents)
    field(:charged_amount_minor, :integer, source: :chargedAmountMinor)
    field(:charged_currency, :string, source: :chargedCurrency)
    # "claimed" (not yet sent), "charging", "paid", "needs_confirmation", "declined" or "voided".
    field(:status, :string, default: "charging")
    field(:stripe_invoice_id, :string, source: :stripeInvoiceId)
    # The invoice's page, where the cardholder confirms a payment the bank asked about.
    field(:confirm_url, :string, source: :confirmUrl)
    field(:failure_code, :string, source: :failureCode)
    field(:started_at, LangWatch.PrismaDateTime, source: :startedAt)
    field(:settled_at, LangWatch.PrismaDateTime, source: :settledAt)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end