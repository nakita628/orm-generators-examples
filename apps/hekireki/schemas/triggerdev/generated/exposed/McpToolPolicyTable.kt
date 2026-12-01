package triggerdev.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Per-organization choice of whether a remote MCP write tool asks for confirmation. No row means ASK. */
object McpToolPolicyTable : IdTable<String>("\"McpToolPolicy\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpToolPolicy_organizationId_fkey\"",
        )
    val toolName = text("toolName")
    val mode = pgEnum("mode", "\"McpConfirmationMode\"", McpConfirmationMode.entries, McpConfirmationMode::dbName)
    val updatedById =
        optReference(
            "updatedById",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"McpToolPolicy_updatedById_fkey\"",
        )
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"McpToolPolicy_pkey\"")

    init {
        index("\"McpToolPolicy_updatedById_idx\"", false, updatedById)
        uniqueIndex("\"McpToolPolicy_organizationId_toolName_key\"", organizationId, toolName)
    }
}
