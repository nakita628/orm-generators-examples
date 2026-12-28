package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
 * project still applies on top, and is checked on every request.
 */
class McpConnectionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, McpConnectionEntity>(McpConnectionTable)

    var grantId by McpConnectionTable.grantId
    var user by UserEntity referencedOn McpConnectionTable.userId
    var userId by McpConnectionTable.userId
    var clientId by McpConnectionTable.clientId
    var clientName by McpConnectionTable.clientName

    /** allProjects includes projects the user joins or creates later. Otherwise only `projects`. */
    var allProjects by McpConnectionTable.allProjects
    val projects by McpConnectionProjectEntity referrersOn McpConnectionProjectTable.connectionId
    var readOnly by McpConnectionTable.readOnly
    var canCreateProjects by McpConnectionTable.canCreateProjects
    var createdAt by McpConnectionTable.createdAt
    var lastUsedAt by McpConnectionTable.lastUsedAt
    var revokedAt by McpConnectionTable.revokedAt
}
