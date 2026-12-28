package rallly.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * The copy of an event in its host's own calendar. The calendar provider
 * invites the guests from it.
 */
class CalendarEntryEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, CalendarEntryEntity>(CalendarEntryTable)

    var scheduledEventId by CalendarEntryTable.scheduledEventId

    /** Whose calendar it is in: the poll owner at booking, not whoever booked */
    var userId by CalendarEntryTable.userId
    var provider by CalendarEntryTable.provider

    /** The account rather than the connection, so an account that is disconnected and connected again can still remove the event */
    var providerAccountId by CalendarEntryTable.providerAccountId
    var providerCalendarId by CalendarEntryTable.providerCalendarId

    /** Chosen by Rallly before the request, so a repeated create cannot make a second event */
    var providerEventId by CalendarEntryTable.providerEventId

    /** Anchors a floating time, fixed at booking so the event matches the meeting */
    var timeZone by CalendarEntryTable.timeZone

    /** Where the host opens it. Set once the provider confirmed the event */
    var url by CalendarEntryTable.url
    var status by CalendarEntryTable.status

    /** Why it could not be created. Set means the guests got Rallly's invites */
    var failureReason by CalendarEntryTable.failureReason

    /** Whether the provider tells the guests when the event is removed */
    var notifyGuests by CalendarEntryTable.notifyGuests

    /** Tries at removing it */
    var attempts by CalendarEntryTable.attempts
    var nextAttemptAt by CalendarEntryTable.nextAttemptAt
    var claimedAt by CalendarEntryTable.claimedAt
    var createdAt by CalendarEntryTable.createdAt
    var updatedAt by CalendarEntryTable.updatedAt
    var scheduledEvent by ScheduledEventEntity referencedOn CalendarEntryTable.scheduledEventId
    var user by UserEntity referencedOn CalendarEntryTable.userId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(CalendarEntryTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
