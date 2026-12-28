package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A hostname an organization bound to one of its own private endpoints (ADR-203). The endpoint
 * is a plain column: the owning service removes the bindings with the endpoint.
 */
class PrivateModelEndpointBindingEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, PrivateModelEndpointBindingEntity>(PrivateModelEndpointBindingTable)

    var organizationId by PrivateModelEndpointBindingTable.organizationId
    var endpointId by PrivateModelEndpointBindingTable.endpointId
    var hostname by PrivateModelEndpointBindingTable.hostname
    var createdById by PrivateModelEndpointBindingTable.createdById
    var createdAt by PrivateModelEndpointBindingTable.createdAt
    var updatedAt by PrivateModelEndpointBindingTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(PrivateModelEndpointBindingTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
