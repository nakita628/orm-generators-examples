package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One auto top-up charge (ADR-253); its id is the Stripe idempotency key of every call it makes. */
class CreditAutoTopUpAttemptEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, CreditAutoTopUpAttemptEntity>(CreditAutoTopUpAttemptTable)

    var agreementId by CreditAutoTopUpAttemptTable.agreementId
    var organizationId by CreditAutoTopUpAttemptTable.organizationId
    var amountUsdCents by CreditAutoTopUpAttemptTable.amountUsdCents
    var chargedAmountMinor by CreditAutoTopUpAttemptTable.chargedAmountMinor
    var chargedCurrency by CreditAutoTopUpAttemptTable.chargedCurrency

    /** "claimed" (not yet sent), "charging", "paid", "needs_confirmation", "declined" or "voided". */
    var status by CreditAutoTopUpAttemptTable.status
    var stripeInvoiceId by CreditAutoTopUpAttemptTable.stripeInvoiceId

    /** The invoice's page, where the cardholder confirms a payment the bank asked about. */
    var confirmUrl by CreditAutoTopUpAttemptTable.confirmUrl
    var failureCode by CreditAutoTopUpAttemptTable.failureCode
    var startedAt by CreditAutoTopUpAttemptTable.startedAt
    var settledAt by CreditAutoTopUpAttemptTable.settledAt
    var createdAt by CreditAutoTopUpAttemptTable.createdAt
    var updatedAt by CreditAutoTopUpAttemptTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(CreditAutoTopUpAttemptTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
