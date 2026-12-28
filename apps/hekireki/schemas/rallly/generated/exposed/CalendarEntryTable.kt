package rallly.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * The copy of an event in its host's own calendar. The calendar provider
 * invites the guests from it.
 */
object CalendarEntryTable : IdTable<String>("calendar_entries") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val scheduledEventId =
        reference(
            "scheduled_event_id",
            ScheduledEventTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "calendar_entries_scheduled_event_id_fkey",
        ).uniqueIndex("calendar_entries_scheduled_event_id_key")

    /** Whose calendar it is in: the poll owner at booking, not whoever booked */
    val userId =
        reference(
            "user_id",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "calendar_entries_user_id_fkey",
        )
    val provider = text("provider")

    /** The account rather than the connection, so an account that is disconnected and connected again can still remove the event */
    val providerAccountId = text("provider_account_id")
    val providerCalendarId = text("provider_calendar_id")

    /** Chosen by Rallly before the request, so a repeated create cannot make a second event */
    val providerEventId = text("provider_event_id")

    /** Anchors a floating time, fixed at booking so the event matches the meeting */
    val timeZone = text("time_zone").nullable()

    /** Where the host opens it. Set once the provider confirmed the event */
    val url = text("url").nullable()
    val status =
        pgEnum("status", "\"calendar_entry_status\"", CalendarEntryStatus.entries, CalendarEntryStatus::dbName).default(
            CalendarEntryStatus.PENDING,
        )

    /** Why it could not be created. Set means the guests got Rallly's invites */
    val failureReason = text("failure_reason").nullable()

    /** Whether the provider tells the guests when the event is removed */
    val notifyGuests = bool("notify_guests").default(true)

    /** Tries at removing it */
    val attempts = integer("attempts").default(0)
    val nextAttemptAt = pgTimestamp("next_attempt_at", 3).nullable()
    val claimedAt = pgTimestamp("claimed_at", 3).nullable()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "calendar_entries_pkey")

    init {
        index("calendar_entries_user_id_idx", false, userId)
        index("calendar_entries_status_next_attempt_at_idx", false, status, nextAttemptAt)
    }
}
