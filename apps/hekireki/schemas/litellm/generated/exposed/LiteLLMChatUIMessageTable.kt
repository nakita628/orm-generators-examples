package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

object LiteLLMChatUIMessageTable : CompositeIdTable("\"LiteLLM_ChatUIMessage\"") {
    val conversationId =
        reference(
            "conversation_id",
            LiteLLMChatUIConversationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ChatUIMessage_conversation_id_fkey\"",
        )
    val seq = integer("seq").entityId()
    val id1 = text("id")
    val role = text("role")
    val parts = jsonb<String>("parts", { it }, { it })
    val model = jsonb<String>("model", { it }, { it }).nullable()
    val a2aAgentId = text("a2a_agent_id").nullable()
    val status = text("status")
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(conversationId, seq, name = "\"LiteLLM_ChatUIMessage_pkey\"")

    init {
        addIdColumn(conversationId)
    }
}
