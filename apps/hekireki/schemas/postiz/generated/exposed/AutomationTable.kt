package postiz.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object AutomationTable : IdTable<String>("\"Automation\"") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.RESTRICT,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Automation_organizationId_fkey\"",
        )
    val name = text("name")
    val platform = text("platform")
    val data = text("data")
    val channels = array("channels", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }
    val activated = bool("activated").default(true)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val deletedAt = pgTimestamp("deletedAt", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "\"Automation_pkey\"")

    init {
        index("\"Automation_organizationId_idx\"", false, organizationId)
        index("\"Automation_deletedAt_idx\"", false, deletedAt)
    }
}
