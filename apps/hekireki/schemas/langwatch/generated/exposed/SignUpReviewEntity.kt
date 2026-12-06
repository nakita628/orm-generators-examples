package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * Whether one account waits on sign-up review (ADR-223 decision 3): held from the doors that
 * spend, mint a credential or send to a URL until accepted. Ids only, so it outlives the attempt
 * sweep; deleted when the account is erased. Platform-wide. Owned by the organization module.
 */
class SignUpReviewEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, SignUpReviewEntity>(SignUpReviewTable)

    /** The screening that decided it: at sign-up, or at the account's first gated door. */
    var screeningId by SignUpReviewTable.screeningId

    /** That screening's verdict: allow, unsure or refuse. */
    var decision by SignUpReviewTable.decision
    var underReview by SignUpReviewTable.underReview

    /** When an operator or an agent accepted it; null while it waits or when it never waited. */
    var settledAt by SignUpReviewTable.settledAt
    var createdAt by SignUpReviewTable.createdAt
}
