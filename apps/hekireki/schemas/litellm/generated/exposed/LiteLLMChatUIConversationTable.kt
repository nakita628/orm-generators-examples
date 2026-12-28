package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

object LiteLLMChatUIConversationTable : IdTable<String>("\"LiteLLM_ChatUIConversation\"") {
    override val id = text("id").entityId()
    val owner = text("owner")
    val title = text("title")
    val defaultModel = text("default_model").nullable()
    val a2aAgentId = text("a2a_agent_id").nullable()
    val pinned = bool("pinned").default(false)
    val archived = bool("archived").default(false)
    val revision = integer("revision").default(0)
    val a2aContextId = text("a2a_context_id").nullable()
    val a2aTaskId = text("a2a_task_id").nullable()
    val active = jsonb<String>("active", { it }, { it }).nullable()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_ChatUIConversation_pkey\"")

    init {
        index("\"LiteLLM_ChatUIConversation_owner_id_idx\"", false, owner, id)
    }
}
