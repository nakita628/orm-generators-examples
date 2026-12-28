package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class GatewayPolicyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GatewayPolicyEntity>(GatewayPolicyTable)

    var organizationId by GatewayPolicyTable.organizationId
    var organization by OrganizationEntity referencedOn GatewayPolicyTable.organizationId
    var type by GatewayPolicyTable.type
    var name by GatewayPolicyTable.name
    var config by GatewayPolicyTable.config
    var createdBy by GatewayPolicyTable.createdBy
    var createdByUser by UserEntity optionalReferencedOn GatewayPolicyTable.createdBy
    var createdAt by GatewayPolicyTable.createdAt
    var updatedAt by GatewayPolicyTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(GatewayPolicyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
