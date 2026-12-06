package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One suspension of one person (account-suspension module, ADR-209): what it changed, so a rerun
 * finishes it and an unsuspend gives back exactly what it took. At most one open row per person
 * (a partial unique index in the migration).
 */
object AccountSuspensionTable : IdTable<String>("\"AccountSuspension\"") {
    override val id = text("id").entityId()
    val userId = text("userId")

    /** suspending, active, failed (out of sweep retries), lifting or lifted. */
    val status = text("status")
    val reason = text("reason")

    /** Who ran it: { kind: "operator" | "agent", operatorUserId, requesterId?, requestId? }. */
    val actor = jsonb<String>("actor", { it }, { it })

    /** The steps the last run could not finish; empty once every step is done. */
    val failedSteps = array("failedSteps", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }

    /** Sweep reruns since the last operator run; at 5 the suspension is failed. */
    val retries = integer("retries").default(0)

    /** When the last run ended, or a sweep claimed a rerun. */
    val lastRunAt = pgTimestamp("lastRunAt", 3).nullable()

    /** What the runs changed, summed. */
    val counts = jsonb<String>("counts", { it }, { it })

    /** Organizations shared with another enabled member, left for a person. */
    val needsHuman = jsonb<String>("needsHuman", { it }, { it }).default("[]")

    /** Whether the account was already retired before the suspension, so a lift leaves it so. */
    val wasDeactivated = bool("wasDeactivated").default(false)

    /** Memberships this suspension disabled, written before each change; a lift re-enables these. */
    val disabledOrganizationIds = array("disabledOrganizationIds", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }

    /** Projects whose workflow runners this suspension stopped. */
    val stoppedProjectIds = array("stoppedProjectIds", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }
    val suspendedAt = pgTimestamp("suspendedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val liftedAt = pgTimestamp("liftedAt", 3).nullable()
    val liftedByUserId = text("liftedByUserId").nullable()
    val liftReason = text("liftReason").nullable()

    /** The lift attempt that may finish the row; a newer attempt overtakes it (ADR-209). */
    val liftAttemptId = text("liftAttemptId").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"AccountSuspension_pkey\"")

    init {
        index("\"AccountSuspension_userId_idx\"", false, userId)
        index("\"AccountSuspension_suspendedAt_idx\"", false, suspendedAt)
        index("\"AccountSuspension_status_idx\"", false, status)
    }
}
