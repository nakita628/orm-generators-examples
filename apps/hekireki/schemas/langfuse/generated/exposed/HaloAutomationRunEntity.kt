package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class HaloAutomationRunEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, HaloAutomationRunEntity>(HaloAutomationRunTable)

    var automationId by HaloAutomationRunTable.automationId
    var automation by HaloAutomationEntity referencedOn HaloAutomationRunTable.automationId
    var occurrenceKey by HaloAutomationRunTable.occurrenceKey
    var scheduledAt by HaloAutomationRunTable.scheduledAt
    var manuallyTriggeredByUserId by HaloAutomationRunTable.manuallyTriggeredByUserId
    var manuallyTriggeredByUser by UserEntity optionalReferencedOn HaloAutomationRunTable.manuallyTriggeredByUserId
    var instruction by HaloAutomationRunTable.instruction
    var status by HaloAutomationRunTable.status
    var reason by HaloAutomationRunTable.reason
    var createdAt by HaloAutomationRunTable.createdAt
    var agentRunId by HaloAutomationRunTable.agentRunId
    var agentRunProjectId by HaloAutomationRunTable.agentRunProjectId
    var agentRun by InAppAgentRunEntity optionalReferencedOn HaloAutomationRunTable
}
