package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class LiteLLMChatUIConversationEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, LiteLLMChatUIConversationEntity>(LiteLLMChatUIConversationTable)

    var owner by LiteLLMChatUIConversationTable.owner
    var title by LiteLLMChatUIConversationTable.title
    var defaultModel by LiteLLMChatUIConversationTable.defaultModel
    var a2aAgentId by LiteLLMChatUIConversationTable.a2aAgentId
    var pinned by LiteLLMChatUIConversationTable.pinned
    var archived by LiteLLMChatUIConversationTable.archived
    var revision by LiteLLMChatUIConversationTable.revision
    var a2aContextId by LiteLLMChatUIConversationTable.a2aContextId
    var a2aTaskId by LiteLLMChatUIConversationTable.a2aTaskId
    var active by LiteLLMChatUIConversationTable.active
    var createdAt by LiteLLMChatUIConversationTable.createdAt
    var updatedAt by LiteLLMChatUIConversationTable.updatedAt
    val messages by LiteLLMChatUIMessageEntity referrersOn LiteLLMChatUIMessageTable.conversationId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(LiteLLMChatUIConversationTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
