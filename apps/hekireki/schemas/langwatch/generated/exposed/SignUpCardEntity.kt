package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One person's card in #new-signups (ADR-228): the state it is drawn from, each event's personal
 * details, and its Slack message. Found by its inbox; swept at 90 days. Erasure tombstones the
 * row (no address, details or state left); what stays in Slack follows ADR-228's own cleanup
 * rules, not this row's. Platform-wide. Owned by the organization module.
 */
class SignUpCardEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, SignUpCardEntity>(SignUpCardTable)

    /** The inbox the card is found by (`cardInboxOf`): every alias of one inbox shares it. */
    var inbox by SignUpCardTable.inbox

    /** The first address seen for this inbox. */
    var email by SignUpCardTable.email

    /** Each event's personal details (address, company and organisation names), by event key. */
    var details by SignUpCardTable.details

    /** The card lane's fold: verdict, chips, thread lines, applied keys, announcement. Null until then. */
    var state by SignUpCardTable.state

    /** The verdict word, beside the state, for the flood count and the digest. */
    var verdict by SignUpCardTable.verdict

    /** null not shown yet, `held` for the flood digest, `digest`, or `card` shown. */
    var announcement by SignUpCardTable.announcement

    /**
     * Live card: every account linked to its inbox. Tombstone or account marker: the accounts it
     * refuses (ADR-228 v4 bot review).
     */
    var userIds by SignUpCardTable.userIds

    /** Event keys whose thread line Slack has. */
    var postedLineKeys by SignUpCardTable.postedLineKeys

    /** Line keys of an erased account scrubbed from a live card, for its lane to delete in Slack. */
    var scrubbedLineKeys by SignUpCardTable.scrubbedLineKeys

    /** Counts scrubs of an erased account: a lane's save from before one fails and is retried. */
    var scrubs by SignUpCardTable.scrubs

    /** The line being posted when a run stopped; looked up in the thread before it is posted again. */
    var pendingLineKey by SignUpCardTable.pendingLineKey
    var slackChannel by SignUpCardTable.slackChannel
    var slackTs by SignUpCardTable.slackTs

    /**
     * Set when the person was erased: the row is a tombstone (no address, no details) that stops a
     * late event recreating the card, until the 90-day sweep.
     */
    var erasedAt by SignUpCardTable.erasedAt

    /** When the card last turned shown or held; the flood counts refusals by it. */
    var announcedAt by SignUpCardTable.announcedAt

    /** Events whose send failed in their request, by event key: the digest run sends them again. */
    var unsent by SignUpCardTable.unsent

    /**
     * On a tombstone: the message key and attempt time of a post whose id was never saved, so a
     * retried lane can find that message and delete it.
     */
    var erasedPost by SignUpCardTable.erasedPost
    var createdAt by SignUpCardTable.createdAt
    var updatedAt by SignUpCardTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(SignUpCardTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
