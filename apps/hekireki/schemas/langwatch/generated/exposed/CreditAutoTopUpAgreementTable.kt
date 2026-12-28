package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An organisation's agreement to auto top-up of prepaid credits (ADR-253), kept for good: a new
 * agreement ends the one before as replaced, and no row is deleted (Visa stored credentials).
 */
object CreditAutoTopUpAgreementTable : IdTable<String>("\"CreditAutoTopUpAgreement\"") {
    override val id = text("id").clientDefault { nanoid(21) }.entityId()
    val organizationId = text("organizationId")

    /** "on", "paused" (a top-up waits for the cardholder) or "ended". */
    val status = text("status").default("on")

    /** The credit each top-up adds, in US cents: the purchase's amount. */
    val amountUsdCents = integer("amountUsdCents")

    /** What each top-up charges before tax, in the minor unit of `chargedCurrency`. */
    val chargedAmountMinor = integer("chargedAmountMinor")
    val chargedCurrency = text("chargedCurrency")
    val thresholdUsdCents = integer("thresholdUsdCents")
    val monthlyLimitUsdCents = integer("monthlyLimitUsdCents")
    val stripeCustomerId = text("stripeCustomerId")

    /** The card saved at the checkout that turned it on. */
    val stripePaymentMethodId = text("stripePaymentMethodId")
    val cardBrand = text("cardBrand")
    val cardLast4 = text("cardLast4")
    val termsVersion = text("termsVersion")

    /** The exact wording shown beside the box and above Pay. */
    val termsText = text("termsText")
    val agreedByUserId = text("agreedByUserId").nullable()
    val agreedAt = pgTimestamp("agreedAt", 3)

    /** The paid checkout that turned it on: a replayed webhook finds this row. */
    val stripeCheckoutSessionId = text("stripeCheckoutSessionId").uniqueIndex("\"CreditAutoTopUpAgreement_stripeCheckoutSessionId_key\"")

    /** The one top-up charging now, claimed by a conditional write. */
    val inFlightAttemptId = text("inFlightAttemptId").nullable()
    val pausedAt = pgTimestamp("pausedAt", 3).nullable()

    /** The pause's "confirm this payment" email is still to be sent; the sweep sends it again. */
    val confirmMailPending = bool("confirmMailPending").default(false)

    /** The UTC month ("2026-12") the "monthly limit reached" email went out for. */
    val limitNoticeMonth = text("limitNoticeMonth").nullable()
    val endedAt = pgTimestamp("endedAt", 3).nullable()

    /** "turned_off", "declined", "not_confirmed", "not_chargeable", "disputed", "refunded" or "replaced". */
    val endReason = text("endReason").nullable()
    val endedByUserId = text("endedByUserId").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"CreditAutoTopUpAgreement_pkey\"")

    init {
        index("\"CreditAutoTopUpAgreement_organizationId_idx\"", false, organizationId)
    }
}
