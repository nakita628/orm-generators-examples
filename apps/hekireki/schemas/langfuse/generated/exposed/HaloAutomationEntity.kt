package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class HaloAutomationEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, HaloAutomationEntity>(HaloAutomationTable)

    var projectId by HaloAutomationTable.projectId
    var project by ProjectEntity referencedOn HaloAutomationTable.projectId
    var createdByUserId by HaloAutomationTable.createdByUserId
    var creator by UserEntity optionalReferencedOn HaloAutomationTable.createdByUserId
    var name by HaloAutomationTable.name
    var instruction by HaloAutomationTable.instruction
    val triggers by HaloAutomationTriggerEntity referrersOn HaloAutomationTriggerTable.automationId
    var scheduleCursor by HaloAutomationTable.scheduleCursor
    var pausedAt by HaloAutomationTable.pausedAt
    var deletedAt by HaloAutomationTable.deletedAt
    var createdAt by HaloAutomationTable.createdAt
    var updatedAt by HaloAutomationTable.updatedAt
    val runs by HaloAutomationRunEntity referrersOn HaloAutomationRunTable.automationId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(HaloAutomationTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
