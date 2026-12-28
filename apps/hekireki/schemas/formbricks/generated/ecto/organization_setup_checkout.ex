defmodule Formbricks.OrganizationSetupCheckout do
  @moduledoc """
  A setup-mode Stripe Checkout session whose plan upgrade has been finalized (ENG-7090). The primary key
  is the claim: finalizing inserts the row before it changes the card or the plan, so a second finalize
  of the same session, concurrent or later, finds it taken and changes nothing.

  @property checkoutSessionId - The Stripe Checkout session id (cs_...)
  @property organizationId - The organization the session upgraded
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          checkout_session_id: String.t(),
          pending_payment_intent_id: String.t() | nil,
          inserted_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil
        }

  schema "OrganizationSetupCheckout" do
    field(:checkout_session_id, :string, primary_key: true)
    # The upgrade payment still waiting for 3D Secure, so a reload shows that step again instead of
    # finalizing the session a second time.
    field(:pending_payment_intent_id, :string)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end