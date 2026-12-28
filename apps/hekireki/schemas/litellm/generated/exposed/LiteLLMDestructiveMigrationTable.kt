package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object LiteLLMDestructiveMigrationTable : IdTable<String>("\"LiteLLM_DestructiveMigration\"") {
    override val id = text("migration_name").entityId()
    val appliedAt = pgTimestamp("applied_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_DestructiveMigration_pkey\"")
}
