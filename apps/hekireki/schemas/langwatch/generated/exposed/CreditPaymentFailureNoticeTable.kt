package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One "your credits payment did not go through" email per failed credits checkout (ADR-250
 * decision 14): claimed before sending, so a redelivered webhook sends nothing.
 */
object CreditPaymentFailureNoticeTable : IdTable<String>("\"CreditPaymentFailureNotice\"") {
    override val id = text("id").clientDefault { nanoid(21) }.entityId()
    val organizationId = text("organizationId")
    val stripeCheckoutSessionId = text("stripeCheckoutSessionId").uniqueIndex("\"CreditPaymentFailureNotice_stripeCheckoutSessionId_key\"")

    /** When the email was claimed, just before it was sent. */
    val claimedAt = pgTimestamp("claimedAt", 3)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"CreditPaymentFailureNotice_pkey\"")

    init {
        index("\"CreditPaymentFailureNotice_organizationId_idx\"", false, organizationId)
    }
}
