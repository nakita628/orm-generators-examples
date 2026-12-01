package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Per-organization choice of whether a remote MCP write tool asks for confirmation. No row means ASK. */
class McpToolPolicyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, McpToolPolicyEntity>(McpToolPolicyTable)

    var organization by OrganizationEntity referencedOn McpToolPolicyTable.organizationId
    var organizationId by McpToolPolicyTable.organizationId
    var toolName by McpToolPolicyTable.toolName
    var mode by McpToolPolicyTable.mode
    var updatedBy by UserEntity optionalReferencedOn McpToolPolicyTable.updatedById
    var updatedById by McpToolPolicyTable.updatedById
    var createdAt by McpToolPolicyTable.createdAt
    var updatedAt by McpToolPolicyTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(McpToolPolicyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
