package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One row per enabled workflow with a Schedule trigger (ADR 0083), written in the transaction that
 * enables, disables or archives it. Kept off the `Workflow` row so a firing never moves its `updatedAt`,
 * which the editor uses to detect conflicting edits. The tick reads the rows whose `nextRunAt` has passed.
 */
class WorkflowScheduleEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, WorkflowScheduleEntity>(WorkflowScheduleTable)

    var createdAt by WorkflowScheduleTable.createdAt
    var updatedAt by WorkflowScheduleTable.updatedAt
    var workflow by WorkflowEntity referencedOn WorkflowScheduleTable.workflowId
    var workflowId by WorkflowScheduleTable.workflowId
    var workspace by WorkspaceEntity referencedOn WorkflowScheduleTable.workspaceId
    var workspaceId by WorkflowScheduleTable.workspaceId

    /** The next scheduled time; moved on by the tick, only from the value it read. */
    var nextRunAt by WorkflowScheduleTable.nextRunAt

    /** The last run this schedule started; a firing while it is queued or running is skipped. */
    var lastRun by WorkflowRunEntity optionalReferencedOn WorkflowScheduleTable.lastRunId
    var lastRunId by WorkflowScheduleTable.lastRunId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(WorkflowScheduleTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
