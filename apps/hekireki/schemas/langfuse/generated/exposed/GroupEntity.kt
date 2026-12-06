package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class GroupEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GroupEntity>(GroupTable)

    var orgId by GroupTable.orgId
    var organization by OrganizationEntity referencedOn GroupTable.orgId
    var displayName by GroupTable.displayName
    var externalId by GroupTable.externalId
    var source by GroupTable.source1
    var createdAt by GroupTable.createdAt
    var updatedAt by GroupTable.updatedAt
    val members by GroupMembershipEntity referrersOn GroupMembershipTable.groupId
    val roleAssignments by RoleAssignmentEntity optionalReferrersOn RoleAssignmentTable.groupId
    val gatewaySpendLimits by GatewaySpendLimitEntity optionalReferrersOn GatewaySpendLimitTable.groupId
    val gatewayGuardrailAssignments by GatewayGuardrailAssignmentEntity optionalReferrersOn GatewayGuardrailAssignmentTable.groupId
    val gatewayModelAccessPolicyAssignments by GatewayModelAccessPolicyAssignmentEntity optionalReferrersOn
        GatewayModelAccessPolicyAssignmentTable.groupId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(GroupTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
