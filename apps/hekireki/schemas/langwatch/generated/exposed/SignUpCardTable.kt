package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One person's card in #new-signups (ADR-228): the state it is drawn from, each event's personal
 * details, and its Slack message. Found by its inbox; swept at 90 days. Erasure tombstones the
 * row (no address, details or state left); what stays in Slack follows ADR-228's own cleanup
 * rules, not this row's. Platform-wide. Owned by the organization module.
 */
object SignUpCardTable : IdTable<String>("\"SignUpCard\"") {
    /**
     * A random id, the card's aggregate id in the event log: nothing links it to a person once
     * this row is erased.
     */
    override val id = text("cardKey").entityId()

    /** The inbox the card is found by (`cardInboxOf`): every alias of one inbox shares it. */
    val inbox = text("inbox").uniqueIndex("\"SignUpCard_inbox_key\"")

    /** The first address seen for this inbox. */
    val email = text("email")

    /** Each event's personal details (address, company and organisation names), by event key. */
    val details = jsonb<String>("details", { it }, { it }).default("{}")

    /** The card lane's fold: verdict, chips, thread lines, applied keys, announcement. Null until then. */
    val state = jsonb<String>("state", { it }, { it }).nullable()

    /** The verdict word, beside the state, for the flood count and the digest. */
    val verdict = text("verdict").nullable()

    /** null not shown yet, `held` for the flood digest, `digest`, or `card` shown. */
    val announcement = text("announcement").nullable()

    /**
     * Live card: every account linked to its inbox. Tombstone or account marker: the accounts it
     * refuses (ADR-228 v4 bot review).
     */
    val userIds = array("userIds", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }

    /** Event keys whose thread line Slack has. */
    val postedLineKeys = array("postedLineKeys", TextColumnType()).nullable()

    /** Line keys of an erased account scrubbed from a live card, for its lane to delete in Slack. */
    val scrubbedLineKeys = array("scrubbedLineKeys", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }

    /** Counts scrubs of an erased account: a lane's save from before one fails and is retried. */
    val scrubs = integer("scrubs").default(0)

    /** The line being posted when a run stopped; looked up in the thread before it is posted again. */
    val pendingLineKey = text("pendingLineKey").nullable()
    val slackChannel = text("slackChannel").nullable()
    val slackTs = text("slackTs").nullable()

    /**
     * Set when the person was erased: the row is a tombstone (no address, no details) that stops a
     * late event recreating the card, until the 90-day sweep.
     */
    val erasedAt = pgTimestamp("erasedAt", 3).nullable()

    /** When the card last turned shown or held; the flood counts refusals by it. */
    val announcedAt = pgTimestamp("announcedAt", 3).nullable()

    /** Events whose send failed in their request, by event key: the digest run sends them again. */
    val unsent = jsonb<String>("unsent", { it }, { it }).nullable()

    /**
     * On a tombstone: the message key and attempt time of a post whose id was never saved, so a
     * retried lane can find that message and delete it.
     */
    val erasedPost = jsonb<String>("erasedPost", { it }, { it }).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"SignUpCard_pkey\"")

    init {
        index("\"SignUpCard_userIds_idx\"", false, userIds, indexType = "gin")
        index("\"SignUpCard_announcement_createdAt_idx\"", false, announcement, createdAt)
        index("\"SignUpCard_announcedAt_idx\"", false, announcedAt)
        index("\"SignUpCard_createdAt_idx\"", false, createdAt)
    }
}
