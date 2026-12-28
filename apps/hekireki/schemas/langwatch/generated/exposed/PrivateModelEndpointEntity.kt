package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A private endpoint staff registered for one organization (ADR-203): the exact addresses of a
 * PrivateLink endpoint's interfaces and the one port it serves. Owned by model-provider.
 */
class PrivateModelEndpointEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, PrivateModelEndpointEntity>(PrivateModelEndpointTable)

    var organizationId by PrivateModelEndpointTable.organizationId
    var name by PrivateModelEndpointTable.name
    var region by PrivateModelEndpointTable.region
    var addresses by PrivateModelEndpointTable.addresses
    var port by PrivateModelEndpointTable.port
    var createdById by PrivateModelEndpointTable.createdById
    var createdAt by PrivateModelEndpointTable.createdAt
    var updatedAt by PrivateModelEndpointTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(PrivateModelEndpointTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
