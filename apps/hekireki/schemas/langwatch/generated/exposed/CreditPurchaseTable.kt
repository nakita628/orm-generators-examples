package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One prepaid credits purchase (ADR-250): a one-off Stripe Checkout payment, spent first on
 * billable Strict PII checks for 12 months. Billing owns it. Amounts are whole US cents.
 */
object CreditPurchaseTable : IdTable<String>("\"CreditPurchase\"") {
    override val id = text("id").clientDefault { nanoid(21) }.entityId()
    val organizationId = text("organizationId")

    /** The credit bought, in US cents, whatever currency the card was charged in. */
    val amountUsdCents = integer("amountUsdCents")

    /** What the card was charged before VAT, in the minor unit of `chargedCurrency` (the same number in EUR as in USD). */
    val chargedAmountMinor = integer("chargedAmountMinor")

    /** "USD" or "EUR". */
    val chargedCurrency = text("chargedCurrency")

    /** One purchase per paid checkout: a replayed webhook finds this row. */
    val stripeCheckoutSessionId = text("stripeCheckoutSessionId").uniqueIndex("\"CreditPurchase_stripeCheckoutSessionId_key\"")
    val stripePaymentIntentId = text("stripePaymentIntentId").nullable()
    val stripeInvoiceId = text("stripeInvoiceId").nullable()
    val purchasedByUserId = text("purchasedByUserId").nullable()

    /** When our webhook recorded the paid checkout, never Stripe's event time. */
    val purchasedAt = pgTimestamp("purchasedAt", 3)

    /** purchasedAt plus 12 calendar months. */
    val expiresAt = pgTimestamp("expiresAt", 3)

    /** "paid", "disputed", "kept" (a dispute we won) or "refunded_by_stripe". */
    val state = text("state").default("paid")
    val disputedAt = pgTimestamp("disputedAt", 3).nullable()
    val keptAt = pgTimestamp("keptAt", 3).nullable()
    val refundedAt = pgTimestamp("refundedAt", 3).nullable()

    /** When "Your credits ran out" went out for this, the newest purchase. */
    val depletionNoticeSentAt = pgTimestamp("depletionNoticeSentAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"CreditPurchase_pkey\"")

    init {
        index("\"CreditPurchase_organizationId_idx\"", false, organizationId)
        index("\"CreditPurchase_stripePaymentIntentId_idx\"", false, stripePaymentIntentId)
    }
}
