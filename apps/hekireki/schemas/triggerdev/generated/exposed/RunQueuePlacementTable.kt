package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Run-queue partition of each environment placed away from today's node (partition 0).
 * No row means partition 0, and so does a RETIRED row: routing ignores its `partition`.
 * A row is created by a unique insert and changed only by
 * compare-and-set on `epoch`.
 * No foreign keys: the row is written before its RuntimeEnvironment row exists, so the
 * environment is placed before its API key can reach any process. A row turns STABLE
 * only after its RuntimeEnvironment row exists. The re-apply job completes or rolls back
 * rows left in PLACING, including ones whose environment was never created.
 */
object RunQueuePlacementTable : IdTable<String>("\"RunQueuePlacement\"") {
    override val id = text("environmentId").entityId()
    val organizationId = text("organizationId")
    val partition = integer("partition")
    val epoch = integer("epoch").default(1)
    val state = pgEnum("state", "\"RunQueuePlacementState\"", RunQueuePlacementState.entries, RunQueuePlacementState::dbName)
    val reason = pgEnum("reason", "\"RunQueuePlacementReason\"", RunQueuePlacementReason.entries, RunQueuePlacementReason::dbName)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"RunQueuePlacement_pkey\"")

    init {
        index("\"RunQueuePlacement_updatedAt_idx\"", false, updatedAt)
    }
}
