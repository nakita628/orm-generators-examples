package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class GatewayModelAccessPolicyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GatewayModelAccessPolicyEntity>(GatewayModelAccessPolicyTable)

    var organizationId by GatewayModelAccessPolicyTable.organizationId
    var organization by OrganizationEntity referencedOn GatewayModelAccessPolicyTable.organizationId
    var name by GatewayModelAccessPolicyTable.name
    var allowedModels by GatewayModelAccessPolicyTable.allowedModels
    var onlyPricedModels by GatewayModelAccessPolicyTable.onlyPricedModels
    var allowFastMode by GatewayModelAccessPolicyTable.allowFastMode
    var maxReasoningLevel by GatewayModelAccessPolicyTable.maxReasoningLevel
    var createdBy by GatewayModelAccessPolicyTable.createdBy
    var createdByUser by UserEntity optionalReferencedOn GatewayModelAccessPolicyTable.createdBy
    var createdAt by GatewayModelAccessPolicyTable.createdAt
    var updatedAt by GatewayModelAccessPolicyTable.updatedAt
    val assignments by GatewayModelAccessPolicyAssignmentEntity referrersOn GatewayModelAccessPolicyAssignmentTable.policyId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(GatewayModelAccessPolicyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
