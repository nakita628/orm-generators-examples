package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object LiteLLMArtifactTableTable : IdTable<String>("\"LiteLLM_ArtifactTable\"") {
    override val id = text("artifact_id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val userId =
        reference(
            "user_id",
            LiteLLMUserTableTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ArtifactTable_user_id_fkey\"",
        )
    val teamId =
        optReference(
            "team_id",
            LiteLLMTeamTableTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ArtifactTable_team_id_fkey\"",
        )
    val title = text("title")
    val visibility = text("visibility").default("private")
    val format = text("format").default("html")
    val storageUrl = text("storage_url").nullable()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_ArtifactTable_pkey\"")

    init {
        index("\"LiteLLM_ArtifactTable_user_id_idx\"", false, userId)
        index("\"LiteLLM_ArtifactTable_team_id_idx\"", false, teamId)
    }
}
