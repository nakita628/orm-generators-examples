package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A setup-mode Stripe Checkout session whose plan upgrade has been finalized (ENG-7090). The primary key
 * is the claim: finalizing inserts the row before it changes the card or the plan, so a second finalize
 * of the same session, concurrent or later, finds it taken and changes nothing.
 *
 * @property checkoutSessionId - The Stripe Checkout session id (cs_...)
 * @property organizationId - The organization the session upgraded
 */
object OrganizationSetupCheckoutTable : IdTable<String>("\"OrganizationSetupCheckout\"") {
    override val id = text("checkout_session_id").entityId()
    val organizationId =
        reference(
            "organization_id",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"OrganizationSetupCheckout_organization_id_fkey\"",
        )
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }

    /**
     * The upgrade payment still waiting for 3D Secure, so a reload shows that step again instead of
     * finalizing the session a second time.
     */
    val pendingPaymentIntentId = text("pending_payment_intent_id").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"OrganizationSetupCheckout_pkey\"")

    init {
        index("\"OrganizationSetupCheckout_organization_id_idx\"", false, organizationId)
    }
}
