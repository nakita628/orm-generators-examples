package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One Stripe dispute on a credits purchase's payment (ADR-250 decision 18): each stamped once,
 * at our clock. The purchase pays for nothing while any of its disputes is open.
 */
class CreditPurchaseDisputeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, CreditPurchaseDisputeEntity>(CreditPurchaseDisputeTable)

    var organizationId by CreditPurchaseDisputeTable.organizationId
    var creditPurchaseId by CreditPurchaseDisputeTable.creditPurchaseId
    var stripePaymentIntentId by CreditPurchaseDisputeTable.stripePaymentIntentId

    /** Stripe's dispute id (dp_...). */
    var stripeDisputeId by CreditPurchaseDisputeTable.stripeDisputeId

    /** When we recorded the chargeback, or the win when its opening was never seen. */
    var disputedAt by CreditPurchaseDisputeTable.disputedAt

    /** When we recorded the win; null while the dispute stops the credit. */
    var keptAt by CreditPurchaseDisputeTable.keptAt
    var createdAt by CreditPurchaseDisputeTable.createdAt
    var updatedAt by CreditPurchaseDisputeTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(CreditPurchaseDisputeTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
