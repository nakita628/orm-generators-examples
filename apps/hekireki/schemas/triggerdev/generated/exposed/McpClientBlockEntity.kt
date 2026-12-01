package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * An OAuth client blocked from an organization's MCP access, for one member or for everyone.
 * scopeKey is the userId for CONNECTION and "*" for ORGANIZATION_CLIENT (a CHECK enforces it).
 */
class McpClientBlockEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, McpClientBlockEntity>(McpClientBlockTable)

    var organization by OrganizationEntity referencedOn McpClientBlockTable.organizationId
    var organizationId by McpClientBlockTable.organizationId
    var scope by McpClientBlockTable.scope
    var user by UserEntity optionalReferencedOn McpClientBlockTable.userId
    var userId by McpClientBlockTable.userId
    var oauthClient by OAuthClientEntity referencedOn McpClientBlockTable.oauthClientId
    var oauthClientId by McpClientBlockTable.oauthClientId
    var scopeKey by McpClientBlockTable.scopeKey
    var blockedBy by UserEntity optionalReferencedOn McpClientBlockTable.blockedById
    var blockedById by McpClientBlockTable.blockedById
    var createdAt by McpClientBlockTable.createdAt
}
