package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One Stripe dispute on a credits purchase's payment (ADR-250 decision 18): each stamped once,
 * at our clock. The purchase pays for nothing while any of its disputes is open.
 */
object CreditPurchaseDisputeTable : IdTable<String>("\"CreditPurchaseDispute\"") {
    override val id = text("id").clientDefault { nanoid(21) }.entityId()
    val organizationId = text("organizationId")
    val creditPurchaseId = text("creditPurchaseId")
    val stripePaymentIntentId = text("stripePaymentIntentId")

    /** Stripe's dispute id (dp_...). */
    val stripeDisputeId = text("stripeDisputeId")

    /** When we recorded the chargeback, or the win when its opening was never seen. */
    val disputedAt = pgTimestamp("disputedAt", 3)

    /** When we recorded the win; null while the dispute stops the credit. */
    val keptAt = pgTimestamp("keptAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"CreditPurchaseDispute_pkey\"")

    init {
        index("\"CreditPurchaseDispute_organizationId_idx\"", false, organizationId)
        index("\"CreditPurchaseDispute_stripePaymentIntentId_idx\"", false, stripePaymentIntentId)
        uniqueIndex("\"CreditPurchaseDispute_creditPurchaseId_stripeDisputeId_key\"", creditPurchaseId, stripeDisputeId)
    }
}
