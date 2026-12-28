package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class LiteLLMArtifactShareTableEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<LiteLLMArtifactShareTableEntity>(LiteLLMArtifactShareTableTable)

    val artifactId by LiteLLMArtifactShareTableTable.artifactId
    val userId by LiteLLMArtifactShareTableTable.userId
    val artifact by LiteLLMArtifactTableEntity referencedOn LiteLLMArtifactShareTableTable.artifactId
    val user by LiteLLMUserTableEntity referencedOn LiteLLMArtifactShareTableTable.userId
}
