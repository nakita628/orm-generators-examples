package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One auto top-up charge (ADR-253); its id is the Stripe idempotency key of every call it makes. */
object CreditAutoTopUpAttemptTable : IdTable<String>("\"CreditAutoTopUpAttempt\"") {
    override val id = text("id").entityId()
    val agreementId = text("agreementId")
    val organizationId = text("organizationId")
    val amountUsdCents = integer("amountUsdCents")
    val chargedAmountMinor = integer("chargedAmountMinor")
    val chargedCurrency = text("chargedCurrency")

    /** "claimed" (not yet sent), "charging", "paid", "needs_confirmation", "declined" or "voided". */
    val status = text("status").default("charging")
    val stripeInvoiceId = text("stripeInvoiceId").nullable().uniqueIndex("\"CreditAutoTopUpAttempt_stripeInvoiceId_key\"")

    /** The invoice's page, where the cardholder confirms a payment the bank asked about. */
    val confirmUrl = text("confirmUrl").nullable()
    val failureCode = text("failureCode").nullable()
    val startedAt = pgTimestamp("startedAt", 3)
    val settledAt = pgTimestamp("settledAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"CreditAutoTopUpAttempt_pkey\"")

    init {
        index("\"CreditAutoTopUpAttempt_organizationId_startedAt_idx\"", false, organizationId, startedAt)
    }
}
