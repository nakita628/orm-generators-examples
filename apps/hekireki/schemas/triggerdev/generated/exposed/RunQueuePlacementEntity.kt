package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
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
class RunQueuePlacementEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, RunQueuePlacementEntity>(RunQueuePlacementTable)

    var organizationId by RunQueuePlacementTable.organizationId
    var partition by RunQueuePlacementTable.partition
    var epoch by RunQueuePlacementTable.epoch
    var state by RunQueuePlacementTable.state
    var reason by RunQueuePlacementTable.reason
    var createdAt by RunQueuePlacementTable.createdAt
    var updatedAt by RunQueuePlacementTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(RunQueuePlacementTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
