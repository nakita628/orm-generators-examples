defmodule LangWatch.CreditPaymentFailureNotice do
  @moduledoc """
  One "your credits payment did not go through" email per failed credits checkout (ADR-250
  decision 14): claimed before sending, so a redelivered webhook sends nothing.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          stripe_checkout_session_id: String.t(),
          claimed_at: DateTime.t(),
          inserted_at: DateTime.t()
        }

  schema "CreditPaymentFailureNotice" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    field(:stripe_checkout_session_id, :string, source: :stripeCheckoutSessionId)
    # When the email was claimed, just before it was sent.
    field(:claimed_at, LangWatch.PrismaDateTime, source: :claimedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end