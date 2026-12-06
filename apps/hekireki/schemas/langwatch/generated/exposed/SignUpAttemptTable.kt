package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One sign-up screening's personal details and verdict (ADR-223), by the screening id the
 * SignUpScreened fact carries; the fact holds ids and enums only. Platform-wide: written before
 * any tenant exists. Owned by the organization module.
 */
object SignUpAttemptTable : IdTable<String>("\"SignUpAttempt\"") {
    override val id = text("screeningId").entityId()

    /** Trimmed and lowercased. */
    val email = text("email")
    val name = text("name").nullable()

    /** `social`, `passkey`, `email`, `existing` or `company`. */
    val door = text("door")

    /** `allow`, `refuse` or `unsure`: what the screening decided, refused or not. */
    val decision = text("decision")

    /** `let_in`, `hard_rule`, `series`, `score` or `model`. */
    val decidedBy = text("decidedBy")
    val signalIds = array("signalIds", TextColumnType()).nullable()
    val underReview = bool("underReview").default(false)

    /** The account the door wrote after this screening; null until it is written. */
    val userId = text("userId").nullable()

    /** How #new-signups heard of it: `card`, `held` for the flood digest, or `digest`; null until then. */
    val announcement = text("announcement").nullable()

    /** How staff settled it: `accepted` or `switched_off`; null while open. */
    val review = text("review").nullable()

    /** The company created or renamed, on the `company` door only (ADR-223 decision 8). */
    val companyName = text("companyName").nullable()

    /** The company name folded with each run of digits read as `#`: what a series check matches on. */
    val companySeriesKey = text("companySeriesKey").nullable()

    /** The company name folded the same way, digits kept: the same name is no look-alike of itself. */
    val companyFoldedName = text("companyFoldedName").nullable()

    /**
     * `allow`, `refuse` or `unsure`: the other layers' verdict where an enforcing decision model gave
     * none, which the runner gate reads; null otherwise (ADR-223).
     */
    val runnerDecision = text("runnerDecision").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"SignUpAttempt_pkey\"")

    init {
        index("\"SignUpAttempt_email_createdAt_idx\"", false, email, createdAt)
        index("\"SignUpAttempt_userId_idx\"", false, userId)
        index("\"SignUpAttempt_createdAt_idx\"", false, createdAt)
        index("\"SignUpAttempt_announcement_createdAt_idx\"", false, announcement, createdAt)
        index("\"SignUpAttempt_companySeriesKey_createdAt_idx\"", false, companySeriesKey, createdAt)
    }
}
