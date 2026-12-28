defmodule LangWatch.CreditPurchaseDispute do
  @moduledoc """
  One Stripe dispute on a credits purchase's payment (ADR-250 decision 18): each stamped once,
  at our clock. The purchase pays for nothing while any of its disputes is open.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          credit_purchase_id: String.t(),
          stripe_payment_intent_id: String.t(),
          stripe_dispute_id: String.t(),
          disputed_at: DateTime.t(),
          kept_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "CreditPurchaseDispute" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    field(:credit_purchase_id, :string, source: :creditPurchaseId)
    field(:stripe_payment_intent_id, :string, source: :stripePaymentIntentId)
    # Stripe's dispute id (dp_...).
    field(:stripe_dispute_id, :string, source: :stripeDisputeId)
    # When we recorded the chargeback, or the win when its opening was never seen.
    field(:disputed_at, LangWatch.PrismaDateTime, source: :disputedAt)
    # When we recorded the win; null while the dispute stops the credit.
    field(:kept_at, LangWatch.PrismaDateTime, source: :keptAt)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end