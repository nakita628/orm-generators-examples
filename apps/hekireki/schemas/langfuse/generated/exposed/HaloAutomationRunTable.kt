package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object HaloAutomationRunTable : IdTable<String>("halo_automation_runs") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val automationId =
        reference(
            "automation_id",
            HaloAutomationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "halo_automation_runs_automation_id_fkey",
        )
    val occurrenceKey = text("occurrence_key").nullable()
    val scheduledAt = pgTimestamp("scheduled_at", 3).nullable()
    val manuallyTriggeredByUserId =
        optReference(
            "manually_triggered_by_user_id",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "halo_automation_runs_manually_triggered_by_user_id_fkey",
        )
    val instruction = text("instruction")
    val status = text("status")
    val reason = text("reason").nullable()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val agentRunId = text("agent_run_id").nullable()
    val agentRunProjectId = text("agent_run_project_id").nullable()
    override val primaryKey = PrimaryKey(id, name = "halo_automation_runs_pkey")

    init {
        index("halo_automation_runs_automation_id_created_at_id_idx", false, automationId, createdAt, id)
        index("halo_automation_runs_status_scheduled_at_idx", false, status, scheduledAt)
        uniqueIndex("halo_automation_runs_automation_id_occurrence_key_key", automationId, occurrenceKey)
        uniqueIndex("halo_automation_runs_agent_run_id_agent_run_project_id_key", agentRunId, agentRunProjectId)
        foreignKey(
            agentRunId to InAppAgentRunTable.id1,
            agentRunProjectId to InAppAgentRunTable.projectId,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            name = "halo_automation_runs_agent_run_id_agent_run_project_id_fkey",
        )
    }
}
