package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class GatewayModelAccessPolicyAssignmentEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GatewayModelAccessPolicyAssignmentEntity>(GatewayModelAccessPolicyAssignmentTable)

    var policyId by GatewayModelAccessPolicyAssignmentTable.policyId
    var policy by GatewayModelAccessPolicyEntity referencedOn GatewayModelAccessPolicyAssignmentTable.policyId
    var organizationId by GatewayModelAccessPolicyAssignmentTable.organizationId
    var organization by OrganizationEntity referencedOn GatewayModelAccessPolicyAssignmentTable.organizationId
    var scope by GatewayModelAccessPolicyAssignmentTable.scope
    var apiKeyId by GatewayModelAccessPolicyAssignmentTable.apiKeyId
    var apiKey by ApiKeyEntity optionalReferencedOn GatewayModelAccessPolicyAssignmentTable.apiKeyId
    var userId by GatewayModelAccessPolicyAssignmentTable.userId
    var user by UserEntity optionalReferencedOn GatewayModelAccessPolicyAssignmentTable.userId
    var groupId by GatewayModelAccessPolicyAssignmentTable.groupId
    var group by GroupEntity optionalReferencedOn GatewayModelAccessPolicyAssignmentTable.groupId
    var createdAt by GatewayModelAccessPolicyAssignmentTable.createdAt
}
