package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Per-organization switches for remote MCP access. No row means everything is allowed. */
class McpOrganizationPolicyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, McpOrganizationPolicyEntity>(McpOrganizationPolicyTable)

    var organization by OrganizationEntity referencedOn McpOrganizationPolicyTable.organizationId
    var organizationId by McpOrganizationPolicyTable.organizationId
    var allowMcp by McpOrganizationPolicyTable.allowMcp
    var allowConnections by McpOrganizationPolicyTable.allowConnections
    var allowPersonalTokens by McpOrganizationPolicyTable.allowPersonalTokens
    var updatedBy by UserEntity optionalReferencedOn McpOrganizationPolicyTable.updatedById
    var updatedById by McpOrganizationPolicyTable.updatedById
    var createdAt by McpOrganizationPolicyTable.createdAt
    var updatedAt by McpOrganizationPolicyTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(McpOrganizationPolicyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
