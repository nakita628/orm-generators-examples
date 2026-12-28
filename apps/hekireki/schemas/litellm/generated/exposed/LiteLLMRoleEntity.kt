package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class LiteLLMRoleEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, LiteLLMRoleEntity>(LiteLLMRoleTable)

    var name by LiteLLMRoleTable.name
    var description by LiteLLMRoleTable.description
    var permissions by LiteLLMRoleTable.permissions
    var version by LiteLLMRoleTable.version
    var createdAt by LiteLLMRoleTable.createdAt
    var createdBy by LiteLLMRoleTable.createdBy
    var updatedAt by LiteLLMRoleTable.updatedAt
    var updatedBy by LiteLLMRoleTable.updatedBy
}
