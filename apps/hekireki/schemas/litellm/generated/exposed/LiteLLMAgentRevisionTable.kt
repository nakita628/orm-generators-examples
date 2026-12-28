package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object LiteLLMAgentRevisionTable : IdTable<String>("\"LiteLLM_AgentRevision\"") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val resourceType = text("resource_type").default("agent")
    val resourceId = text("resource_id")
    val teamId = text("team_id").nullable()
    val teamCreatedAt = pgTimestamptz("team_created_at", 3).nullable()
    val kind = text("kind")
    val madeFrom = integer("made_from").nullable()
    val version = integer("version").nullable()
    val restoredFrom = integer("restored_from").nullable()
    val status = text("status")
    val createdBy = text("created_by")
    val createdAt = pgTimestamptz("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val decidedBy = text("decided_by").nullable()
    val decidedAt = pgTimestamptz("decided_at", 3).nullable()
    val note = varchar("note", 2000).nullable()
    val config = text("config").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_AgentRevision_pkey\"")

    init {
        index("\"LiteLLM_AgentRevision_kind_created_at_id_idx\"", false, kind, createdAt, id)
        index("\"LiteLLM_AgentRevision_kind_status_created_at_id_idx\"", false, kind, status, createdAt, id)
        index("\"LiteLLM_AgentRevision_kind_created_by_created_at_id_idx\"", false, kind, createdBy, createdAt, id)
        index("LiteLLM_AgentRevision_kind_created_by_status_created_at_id_idx", false, kind, createdBy, status, createdAt, id)
        index("\"LiteLLM_AgentRevision_kind_resource_id_created_at_id_idx\"", false, kind, resourceId, createdAt, id)
        uniqueIndex("\"LiteLLM_AgentRevision_resource_type_resource_id_version_key\"", resourceType, resourceId, version)
    }
}
