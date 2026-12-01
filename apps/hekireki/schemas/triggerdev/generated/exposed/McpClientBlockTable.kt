package triggerdev.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An OAuth client blocked from an organization's MCP access, for one member or for everyone.
 * scopeKey is the userId for CONNECTION and "*" for ORGANIZATION_CLIENT (a CHECK enforces it).
 */
object McpClientBlockTable : IdTable<String>("\"McpClientBlock\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpClientBlock_organizationId_fkey\"",
        )
    val scope = pgEnum("scope", "\"McpClientBlockScope\"", McpClientBlockScope.entries, McpClientBlockScope::dbName)
    val userId =
        optReference(
            "userId",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpClientBlock_userId_fkey\"",
        )
    val oauthClientId =
        reference(
            "oauthClientId",
            OAuthClientTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpClientBlock_oauthClientId_fkey\"",
        )
    val scopeKey = text("scopeKey")
    val blockedById =
        optReference(
            "blockedById",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpClientBlock_blockedById_fkey\"",
        )
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"McpClientBlock_pkey\"")

    init {
        index("\"McpClientBlock_userId_idx\"", false, userId)
        index("\"McpClientBlock_oauthClientId_idx\"", false, oauthClientId)
        index("\"McpClientBlock_blockedById_idx\"", false, blockedById)
        uniqueIndex("\"McpClientBlock_organizationId_oauthClientId_scopeKey_key\"", organizationId, oauthClientId, scopeKey)
    }
}
