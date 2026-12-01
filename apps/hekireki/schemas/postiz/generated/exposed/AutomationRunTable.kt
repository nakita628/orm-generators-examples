package postiz.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object AutomationRunTable : IdTable<String>("\"AutomationRun\"") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.RESTRICT,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"AutomationRun_organizationId_fkey\"",
        )
    val automationId =
        reference(
            "automationId",
            AutomationTable,
            onDelete = ReferenceOption.RESTRICT,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"AutomationRun_automationId_fkey\"",
        )
    val integrationId = text("integrationId")
    val platform = text("platform")
    val accountId = text("accountId")
    val postId = text("postId").nullable()
    val releaseId = text("releaseId")
    val eventId = text("eventId")
    val senderId = text("senderId")
    val senderName = text("senderName").nullable()
    val text = text("text")
    val status =
        pgEnum("status", "\"AutomationRunStatus\"", AutomationRunStatus.entries, AutomationRunStatus::dbName).default(
            AutomationRunStatus.QUEUED,
        )
    val reason = text("reason").nullable()
    val replyId = text("replyId").nullable()
    val messageId = text("messageId").nullable()
    val recipientId = text("recipientId").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"AutomationRun_pkey\"")

    init {
        index("\"AutomationRun_organizationId_status_createdAt_idx\"", false, organizationId, status, createdAt)
        index("\"AutomationRun_organizationId_senderId_createdAt_idx\"", false, organizationId, senderId, createdAt)
        index("\"AutomationRun_integrationId_status_createdAt_idx\"", false, integrationId, status, createdAt)
        index("\"AutomationRun_automationId_senderId_createdAt_idx\"", false, automationId, senderId, createdAt)
        index("\"AutomationRun_platform_accountId_senderId_idx\"", false, platform, accountId, senderId)
        index("\"AutomationRun_platform_accountId_recipientId_idx\"", false, platform, accountId, recipientId)
        index("\"AutomationRun_postId_idx\"", false, postId)
        index("\"AutomationRun_createdAt_idx\"", false, createdAt)
        uniqueIndex("\"AutomationRun_integrationId_eventId_key\"", integrationId, eventId)
        uniqueIndex("\"AutomationRun_automationId_releaseId_senderId_key\"", automationId, releaseId, senderId)
    }
}
