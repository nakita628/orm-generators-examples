package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One row per enabled workflow with a Schedule trigger (ADR 0083), written in the transaction that
 * enables, disables or archives it. Kept off the `Workflow` row so a firing never moves its `updatedAt`,
 * which the editor uses to detect conflicting edits. The tick reads the rows whose `nextRunAt` has passed.
 */
object WorkflowScheduleTable : IdTable<String>("\"WorkflowSchedule\"") {
    override val id = text("id").clientDefault { CUID.randomCUID2().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val workflowId =
        reference(
            "workflowId",
            WorkflowTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"WorkflowSchedule_workflowId_fkey\"",
        ).uniqueIndex("\"WorkflowSchedule_workflowId_key\"")
    val workspaceId =
        reference(
            "workspaceId",
            WorkspaceTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"WorkflowSchedule_workspaceId_fkey\"",
        )

    /** The next scheduled time; moved on by the tick, only from the value it read. */
    val nextRunAt = pgTimestamp("nextRunAt", 3)
    val lastRunId =
        optReference(
            "lastRunId",
            WorkflowRunTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"WorkflowSchedule_lastRunId_fkey\"",
        )
    override val primaryKey = PrimaryKey(id, name = "\"WorkflowSchedule_pkey\"")

    init {
        index("\"WorkflowSchedule_nextRunAt_idx\"", false, nextRunAt)
        index("\"WorkflowSchedule_workspaceId_idx\"", false, workspaceId)
    }
}
