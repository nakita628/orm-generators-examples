package jitsu.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class DomainClaimEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DomainClaimEntity>(DomainClaimTable)

    var workspaceId by DomainClaimTable.workspaceId
    var domain by DomainClaimTable.domain
    var status by DomainClaimTable.status
    var verifiedAt by DomainClaimTable.verifiedAt
    var verifiedVia by DomainClaimTable.verifiedVia
    var verifiedValue by DomainClaimTable.verifiedValue
    var lastCheckedAt by DomainClaimTable.lastCheckedAt
    var lastError by DomainClaimTable.lastError
    var createdAt by DomainClaimTable.createdAt
    var updatedAt by DomainClaimTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DomainClaimTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
