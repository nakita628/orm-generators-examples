package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An organisation's agreement to auto top-up of prepaid credits (ADR-253), kept for good: a new
 * agreement ends the one before as replaced, and no row is deleted (Visa stored credentials).
 */
class CreditAutoTopUpAgreementEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, CreditAutoTopUpAgreementEntity>(CreditAutoTopUpAgreementTable)

    var organizationId by CreditAutoTopUpAgreementTable.organizationId

    /** "on", "paused" (a top-up waits for the cardholder) or "ended". */
    var status by CreditAutoTopUpAgreementTable.status

    /** The credit each top-up adds, in US cents: the purchase's amount. */
    var amountUsdCents by CreditAutoTopUpAgreementTable.amountUsdCents

    /** What each top-up charges before tax, in the minor unit of `chargedCurrency`. */
    var chargedAmountMinor by CreditAutoTopUpAgreementTable.chargedAmountMinor
    var chargedCurrency by CreditAutoTopUpAgreementTable.chargedCurrency
    var thresholdUsdCents by CreditAutoTopUpAgreementTable.thresholdUsdCents
    var monthlyLimitUsdCents by CreditAutoTopUpAgreementTable.monthlyLimitUsdCents
    var stripeCustomerId by CreditAutoTopUpAgreementTable.stripeCustomerId

    /** The card saved at the checkout that turned it on. */
    var stripePaymentMethodId by CreditAutoTopUpAgreementTable.stripePaymentMethodId
    var cardBrand by CreditAutoTopUpAgreementTable.cardBrand
    var cardLast4 by CreditAutoTopUpAgreementTable.cardLast4
    var termsVersion by CreditAutoTopUpAgreementTable.termsVersion

    /** The exact wording shown beside the box and above Pay. */
    var termsText by CreditAutoTopUpAgreementTable.termsText
    var agreedByUserId by CreditAutoTopUpAgreementTable.agreedByUserId
    var agreedAt by CreditAutoTopUpAgreementTable.agreedAt

    /** The paid checkout that turned it on: a replayed webhook finds this row. */
    var stripeCheckoutSessionId by CreditAutoTopUpAgreementTable.stripeCheckoutSessionId

    /** The one top-up charging now, claimed by a conditional write. */
    var inFlightAttemptId by CreditAutoTopUpAgreementTable.inFlightAttemptId
    var pausedAt by CreditAutoTopUpAgreementTable.pausedAt

    /** The pause's "confirm this payment" email is still to be sent; the sweep sends it again. */
    var confirmMailPending by CreditAutoTopUpAgreementTable.confirmMailPending

    /** The UTC month ("2026-12") the "monthly limit reached" email went out for. */
    var limitNoticeMonth by CreditAutoTopUpAgreementTable.limitNoticeMonth
    var endedAt by CreditAutoTopUpAgreementTable.endedAt

    /** "turned_off", "declined", "not_confirmed", "not_chargeable", "disputed", "refunded" or "replaced". */
    var endReason by CreditAutoTopUpAgreementTable.endReason
    var endedByUserId by CreditAutoTopUpAgreementTable.endedByUserId
    var createdAt by CreditAutoTopUpAgreementTable.createdAt
    var updatedAt by CreditAutoTopUpAgreementTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(CreditAutoTopUpAgreementTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
