package litellm.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object LiteLLMRoleTable : IdTable<String>("\"LiteLLM_Role\"") {
    override val id = text("role_id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val name = text("name").uniqueIndex("\"LiteLLM_Role_name_key\"")
    val description = text("description").default("")
    val permissions = array("permissions", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }
    val version = integer("version").default(1)
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val createdBy = text("created_by")
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedBy = text("updated_by")
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_Role_pkey\"")
}
