package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One prepaid credits purchase (ADR-250): a one-off Stripe Checkout payment, spent first on
 * billable Strict PII checks for 12 months. Billing owns it. Amounts are whole US cents.
 */
class CreditPurchaseEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, CreditPurchaseEntity>(CreditPurchaseTable)

    var organizationId by CreditPurchaseTable.organizationId

    /** The credit bought, in US cents, whatever currency the card was charged in. */
    var amountUsdCents by CreditPurchaseTable.amountUsdCents

    /** What the card was charged before VAT, in the minor unit of `chargedCurrency` (the same number in EUR as in USD). */
    var chargedAmountMinor by CreditPurchaseTable.chargedAmountMinor

    /** "USD" or "EUR". */
    var chargedCurrency by CreditPurchaseTable.chargedCurrency

    /** One purchase per paid checkout: a replayed webhook finds this row. */
    var stripeCheckoutSessionId by CreditPurchaseTable.stripeCheckoutSessionId
    var stripePaymentIntentId by CreditPurchaseTable.stripePaymentIntentId
    var stripeInvoiceId by CreditPurchaseTable.stripeInvoiceId
    var purchasedByUserId by CreditPurchaseTable.purchasedByUserId

    /** When our webhook recorded the paid checkout, never Stripe's event time. */
    var purchasedAt by CreditPurchaseTable.purchasedAt

    /** purchasedAt plus 12 calendar months. */
    var expiresAt by CreditPurchaseTable.expiresAt

    /** "paid", "disputed", "kept" (a dispute we won) or "refunded_by_stripe". */
    var state by CreditPurchaseTable.state
    var disputedAt by CreditPurchaseTable.disputedAt
    var keptAt by CreditPurchaseTable.keptAt
    var refundedAt by CreditPurchaseTable.refundedAt

    /** When "Your credits ran out" went out for this, the newest purchase. */
    var depletionNoticeSentAt by CreditPurchaseTable.depletionNoticeSentAt
    var createdAt by CreditPurchaseTable.createdAt
    var updatedAt by CreditPurchaseTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(CreditPurchaseTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
