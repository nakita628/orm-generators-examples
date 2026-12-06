package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Whether one account waits on sign-up review (ADR-223 decision 3): held from the doors that
 * spend, mint a credential or send to a URL until accepted. Ids only, so it outlives the attempt
 * sweep; deleted when the account is erased. Platform-wide. Owned by the organization module.
 */
object SignUpReviewTable : IdTable<String>("\"SignUpReview\"") {
    override val id = text("userId").entityId()

    /** The screening that decided it: at sign-up, or at the account's first gated door. */
    val screeningId = text("screeningId")

    /** That screening's verdict: allow, unsure or refuse. */
    val decision = text("decision")
    val underReview = bool("underReview")

    /** When an operator or an agent accepted it; null while it waits or when it never waited. */
    val settledAt = pgTimestamp("settledAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"SignUpReview_pkey\"")
}
