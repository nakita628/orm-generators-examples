package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class LiteLLMAgentRevisionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, LiteLLMAgentRevisionEntity>(LiteLLMAgentRevisionTable)

    var resourceType by LiteLLMAgentRevisionTable.resourceType
    var resourceId by LiteLLMAgentRevisionTable.resourceId
    var teamId by LiteLLMAgentRevisionTable.teamId
    var teamCreatedAt by LiteLLMAgentRevisionTable.teamCreatedAt
    var kind by LiteLLMAgentRevisionTable.kind
    var madeFrom by LiteLLMAgentRevisionTable.madeFrom
    var version by LiteLLMAgentRevisionTable.version
    var restoredFrom by LiteLLMAgentRevisionTable.restoredFrom
    var status by LiteLLMAgentRevisionTable.status
    var createdBy by LiteLLMAgentRevisionTable.createdBy
    var createdAt by LiteLLMAgentRevisionTable.createdAt
    var decidedBy by LiteLLMAgentRevisionTable.decidedBy
    var decidedAt by LiteLLMAgentRevisionTable.decidedAt
    var note by LiteLLMAgentRevisionTable.note
    var config by LiteLLMAgentRevisionTable.config
}
