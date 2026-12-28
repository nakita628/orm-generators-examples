package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Durable delivery metadata, owned by the dataset. Failure never pauses classification. */
class TaxonomyContextDeliveryEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, TaxonomyContextDeliveryEntity>(TaxonomyContextDeliveryTable)

    val feedbackDirectory by FeedbackDirectoryEntity referencedOn TaxonomyContextDeliveryTable.id
    var desiredVersion by TaxonomyContextDeliveryTable.desiredVersion
    var desiredGraphId by TaxonomyContextDeliveryTable.desiredGraphId
    var desiredGraphRevision by TaxonomyContextDeliveryTable.desiredGraphRevision
    var appliedVersion by TaxonomyContextDeliveryTable.appliedVersion
    var appliedGraphId by TaxonomyContextDeliveryTable.appliedGraphId
    var appliedGraphRevision by TaxonomyContextDeliveryTable.appliedGraphRevision
    var appliedContentHash by TaxonomyContextDeliveryTable.appliedContentHash
    var attempts by TaxonomyContextDeliveryTable.attempts
    var nextAttemptAt by TaxonomyContextDeliveryTable.nextAttemptAt
    var leaseToken by TaxonomyContextDeliveryTable.leaseToken
    var leaseExpiresAt by TaxonomyContextDeliveryTable.leaseExpiresAt
    var correlationId by TaxonomyContextDeliveryTable.correlationId
    var lastFailureCategory by TaxonomyContextDeliveryTable.lastFailureCategory
    var createdAt by TaxonomyContextDeliveryTable.createdAt
    var updatedAt by TaxonomyContextDeliveryTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(TaxonomyContextDeliveryTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
