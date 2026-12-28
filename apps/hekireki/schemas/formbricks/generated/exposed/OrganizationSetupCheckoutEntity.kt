package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * A setup-mode Stripe Checkout session whose plan upgrade has been finalized (ENG-7090). The primary key
 * is the claim: finalizing inserts the row before it changes the card or the plan, so a second finalize
 * of the same session, concurrent or later, finds it taken and changes nothing.
 *
 * @property checkoutSessionId - The Stripe Checkout session id (cs_...)
 * @property organizationId - The organization the session upgraded
 */
class OrganizationSetupCheckoutEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, OrganizationSetupCheckoutEntity>(OrganizationSetupCheckoutTable)

    var organizationId by OrganizationSetupCheckoutTable.organizationId
    var organization by OrganizationEntity referencedOn OrganizationSetupCheckoutTable.organizationId
    var createdAt by OrganizationSetupCheckoutTable.createdAt

    /**
     * The upgrade payment still waiting for 3D Secure, so a reload shows that step again instead of
     * finalizing the session a second time.
     */
    var pendingPaymentIntentId by OrganizationSetupCheckoutTable.pendingPaymentIntentId
}
