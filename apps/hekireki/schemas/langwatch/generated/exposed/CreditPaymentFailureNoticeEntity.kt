package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One "your credits payment did not go through" email per failed credits checkout (ADR-250
 * decision 14): claimed before sending, so a redelivered webhook sends nothing.
 */
class CreditPaymentFailureNoticeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, CreditPaymentFailureNoticeEntity>(CreditPaymentFailureNoticeTable)

    var organizationId by CreditPaymentFailureNoticeTable.organizationId
    var stripeCheckoutSessionId by CreditPaymentFailureNoticeTable.stripeCheckoutSessionId

    /** When the email was claimed, just before it was sent. */
    var claimedAt by CreditPaymentFailureNoticeTable.claimedAt
    var createdAt by CreditPaymentFailureNoticeTable.createdAt
}
