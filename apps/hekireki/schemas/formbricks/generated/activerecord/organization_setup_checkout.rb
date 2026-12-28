# A setup-mode Stripe Checkout session whose plan upgrade has been finalized (ENG-7090). The primary key
# is the claim: finalizing inserts the row before it changes the card or the plan, so a second finalize
# of the same session, concurrent or later, finds it taken and changes nothing.
#
# @property checkoutSessionId - The Stripe Checkout session id (cs_...)
# @property organizationId - The organization the session upgraded
#
# pending_payment_intent_id:: The upgrade payment still waiting for 3D Secure, so a reload shows that step again instead of
#   finalizing the session a second time.
class OrganizationSetupCheckout < ApplicationRecord
  self.table_name = "OrganizationSetupCheckout"
  self.primary_key = "checkout_session_id"

  belongs_to :organization, inverse_of: :setup_checkouts
end
