package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class LiteLLMRoleAssignmentEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<LiteLLMRoleAssignmentEntity>(LiteLLMRoleAssignmentTable)

    val userId by LiteLLMRoleAssignmentTable.userId
    val roleId by LiteLLMRoleAssignmentTable.roleId
    var assignedBy by LiteLLMRoleAssignmentTable.assignedBy
    var createdAt by LiteLLMRoleAssignmentTable.createdAt
    val user by LiteLLMUserTableEntity referencedOn LiteLLMRoleAssignmentTable.userId
}
