package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class LiteLLMChatUIMessageEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<LiteLLMChatUIMessageEntity>(LiteLLMChatUIMessageTable)

    val conversationId by LiteLLMChatUIMessageTable.conversationId
    val seq by LiteLLMChatUIMessageTable.seq
    var id1 by LiteLLMChatUIMessageTable.id1
    var role by LiteLLMChatUIMessageTable.role
    var parts by LiteLLMChatUIMessageTable.parts
    var model by LiteLLMChatUIMessageTable.model
    var a2aAgentId by LiteLLMChatUIMessageTable.a2aAgentId
    var status by LiteLLMChatUIMessageTable.status
    var createdAt by LiteLLMChatUIMessageTable.createdAt
    val conversation by LiteLLMChatUIConversationEntity referencedOn LiteLLMChatUIMessageTable.conversationId
}
