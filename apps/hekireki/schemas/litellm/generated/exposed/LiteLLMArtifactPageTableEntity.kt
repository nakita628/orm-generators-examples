package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class LiteLLMArtifactPageTableEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, LiteLLMArtifactPageTableEntity>(LiteLLMArtifactPageTableTable)

    var content by LiteLLMArtifactPageTableTable.content
    val artifact by LiteLLMArtifactTableEntity referencedOn LiteLLMArtifactPageTableTable.id
}
