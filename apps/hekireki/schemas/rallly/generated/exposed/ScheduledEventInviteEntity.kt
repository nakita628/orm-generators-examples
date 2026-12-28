package rallly.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class ScheduledEventInviteEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ScheduledEventInviteEntity>(ScheduledEventInviteTable)

    var uid by ScheduledEventInviteTable.uid

    /** Per registration link: grants access to this registration without a session. App minted at creation, CSPRNG alphanumeric ≥32 chars (nanoid customAlphabet), never a DB default so a code path that forgets to mint is caught. Rows that predate minting were backfilled with gen_random_uuid() hex */
    var token by ScheduledEventInviteTable.token
    var scheduledEventId by ScheduledEventInviteTable.scheduledEventId
    var inviteeName by ScheduledEventInviteTable.inviteeName
    var inviteeEmail by ScheduledEventInviteTable.inviteeEmail
    var inviteeId by ScheduledEventInviteTable.inviteeId
    var inviteeTimeZone by ScheduledEventInviteTable.inviteeTimeZone
    var inviteeLocale by ScheduledEventInviteTable.inviteeLocale

    /** The host chose to invite this person when booking. An event has an invite for every participant with an email, including those the host left out, so only these may be named to other guests or added to a calendar event */
    var onGuestList by ScheduledEventInviteTable.onGuestList
    var status by ScheduledEventInviteTable.status
    var createdAt by ScheduledEventInviteTable.createdAt
    var updatedAt by ScheduledEventInviteTable.updatedAt
    var scheduledEvent by ScheduledEventEntity referencedOn ScheduledEventInviteTable.scheduledEventId
    var user by UserEntity optionalReferencedOn ScheduledEventInviteTable.inviteeId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ScheduledEventInviteTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
