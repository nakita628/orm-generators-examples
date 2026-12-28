package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class GatewayPolicyAssignmentEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GatewayPolicyAssignmentEntity>(GatewayPolicyAssignmentTable)

    var policyId by GatewayPolicyAssignmentTable.policyId
    var policyType by GatewayPolicyAssignmentTable.policyType
    var organizationId by GatewayPolicyAssignmentTable.organizationId
    var organization by OrganizationEntity referencedOn GatewayPolicyAssignmentTable.organizationId
    var scope by GatewayPolicyAssignmentTable.scope
    var apiKeyId by GatewayPolicyAssignmentTable.apiKeyId
    var apiKey by ApiKeyEntity optionalReferencedOn GatewayPolicyAssignmentTable.apiKeyId
    var userId by GatewayPolicyAssignmentTable.userId
    var user by UserEntity optionalReferencedOn GatewayPolicyAssignmentTable.userId
    var groupId by GatewayPolicyAssignmentTable.groupId
    var group by GroupEntity optionalReferencedOn GatewayPolicyAssignmentTable.groupId
    var createdAt by GatewayPolicyAssignmentTable.createdAt
}
