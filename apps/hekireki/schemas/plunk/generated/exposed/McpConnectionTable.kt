package plunk.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

/**
 * An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
 * project still applies on top, and is checked on every request.
 */
object McpConnectionTable : IdTable<String>("mcp_connections") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val grantId = text("grantId").uniqueIndex("\"mcp_connections_grantId_key\"")
    val userId =
        reference(
            "userId",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"mcp_connections_userId_fkey\"",
        )
    val clientId = text("clientId")
    val clientName = text("clientName")

    /** allProjects includes projects the user joins or creates later. Otherwise only `projects`. */
    val allProjects = bool("allProjects").default(false)
    val readOnly = bool("readOnly").default(false)
    val canCreateProjects = bool("canCreateProjects").default(false)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val lastUsedAt = pgTimestamp("lastUsedAt", 3).nullable()
    val revokedAt = pgTimestamp("revokedAt", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "mcp_connections_pkey")

    init {
        index("\"mcp_connections_userId_revokedAt_idx\"", false, userId, revokedAt)
        index("\"mcp_connections_clientId_idx\"", false, clientId)
    }
}
