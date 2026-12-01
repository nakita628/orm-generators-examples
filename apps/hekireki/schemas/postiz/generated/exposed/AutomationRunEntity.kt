package postiz.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class AutomationRunEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, AutomationRunEntity>(AutomationRunTable)

    var organizationId by AutomationRunTable.organizationId
    var automationId by AutomationRunTable.automationId
    var integrationId by AutomationRunTable.integrationId
    var platform by AutomationRunTable.platform
    var accountId by AutomationRunTable.accountId
    var postId by AutomationRunTable.postId
    var releaseId by AutomationRunTable.releaseId
    var eventId by AutomationRunTable.eventId
    var senderId by AutomationRunTable.senderId
    var senderName by AutomationRunTable.senderName
    var text by AutomationRunTable.text
    var status by AutomationRunTable.status
    var reason by AutomationRunTable.reason
    var replyId by AutomationRunTable.replyId
    var messageId by AutomationRunTable.messageId
    var recipientId by AutomationRunTable.recipientId
    var createdAt by AutomationRunTable.createdAt
    var updatedAt by AutomationRunTable.updatedAt
    var automation by AutomationEntity referencedOn AutomationRunTable.automationId
    var organization by OrganizationEntity referencedOn AutomationRunTable.organizationId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(AutomationRunTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
