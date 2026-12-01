package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Ingestion batches refused for the plan limit, one row per project and UTC day, owned by trace. */
class TracePlanLimitRefusalEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<TracePlanLimitRefusalEntity>(TracePlanLimitRefusalTable)

    val projectId by TracePlanLimitRefusalTable.projectId
    val day by TracePlanLimitRefusalTable.day
    var refusals by TracePlanLimitRefusalTable.refusals
    var updatedAt by TracePlanLimitRefusalTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(TracePlanLimitRefusalTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
