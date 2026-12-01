package triggerdev.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Per-organization switches for remote MCP access. No row means everything is allowed. */
object McpOrganizationPolicyTable : IdTable<String>("\"McpOrganizationPolicy\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpOrganizationPolicy_organizationId_fkey\"",
        ).uniqueIndex("\"McpOrganizationPolicy_organizationId_key\"")
    val allowMcp = bool("allowMcp").default(true)
    val allowConnections = bool("allowConnections").default(true)
    val allowPersonalTokens = bool("allowPersonalTokens").default(true)
    val updatedById =
        optReference(
            "updatedById",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpOrganizationPolicy_updatedById_fkey\"",
        )
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"McpOrganizationPolicy_pkey\"")

    init {
        index("\"McpOrganizationPolicy_updatedById_idx\"", false, updatedById)
    }
}
