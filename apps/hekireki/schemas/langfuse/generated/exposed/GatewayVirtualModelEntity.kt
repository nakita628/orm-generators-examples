package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class GatewayVirtualModelEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GatewayVirtualModelEntity>(GatewayVirtualModelTable)

    var organizationId by GatewayVirtualModelTable.organizationId
    var organization by OrganizationEntity referencedOn GatewayVirtualModelTable.organizationId
    var slug by GatewayVirtualModelTable.slug
    var steps by GatewayVirtualModelTable.steps
    var createdBy by GatewayVirtualModelTable.createdBy
    var createdByUser by UserEntity optionalReferencedOn GatewayVirtualModelTable.createdBy
    var createdAt by GatewayVirtualModelTable.createdAt
    var updatedAt by GatewayVirtualModelTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(GatewayVirtualModelTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
