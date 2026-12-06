package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One sign-up screening's personal details and verdict (ADR-223), by the screening id the
 * SignUpScreened fact carries; the fact holds ids and enums only. Platform-wide: written before
 * any tenant exists. Owned by the organization module.
 */
class SignUpAttemptEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, SignUpAttemptEntity>(SignUpAttemptTable)

    /** Trimmed and lowercased. */
    var email by SignUpAttemptTable.email
    var name by SignUpAttemptTable.name

    /** `social`, `passkey`, `email`, `existing` or `company`. */
    var door by SignUpAttemptTable.door

    /** `allow`, `refuse` or `unsure`: what the screening decided, refused or not. */
    var decision by SignUpAttemptTable.decision

    /** `let_in`, `hard_rule`, `series`, `score` or `model`. */
    var decidedBy by SignUpAttemptTable.decidedBy
    var signalIds by SignUpAttemptTable.signalIds
    var underReview by SignUpAttemptTable.underReview

    /** The account the door wrote after this screening; null until it is written. */
    var userId by SignUpAttemptTable.userId

    /** How #new-signups heard of it: `card`, `held` for the flood digest, or `digest`; null until then. */
    var announcement by SignUpAttemptTable.announcement

    /** How staff settled it: `accepted` or `switched_off`; null while open. */
    var review by SignUpAttemptTable.review

    /** The company created or renamed, on the `company` door only (ADR-223 decision 8). */
    var companyName by SignUpAttemptTable.companyName

    /** The company name folded with each run of digits read as `#`: what a series check matches on. */
    var companySeriesKey by SignUpAttemptTable.companySeriesKey

    /** The company name folded the same way, digits kept: the same name is no look-alike of itself. */
    var companyFoldedName by SignUpAttemptTable.companyFoldedName

    /**
     * `allow`, `refuse` or `unsure`: the other layers' verdict where an enforcing decision model gave
     * none, which the runner gate reads; null otherwise (ADR-223).
     */
    var runnerDecision by SignUpAttemptTable.runnerDecision
    var createdAt by SignUpAttemptTable.createdAt
}
