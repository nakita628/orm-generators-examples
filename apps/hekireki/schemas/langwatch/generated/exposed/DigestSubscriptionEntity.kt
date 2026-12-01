package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** A person's opt-out of the digest. No row, or no `unsubscribedAt`: subscribed. */
class DigestSubscriptionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DigestSubscriptionEntity>(DigestSubscriptionTable)

    var unsubscribedAt by DigestSubscriptionTable.unsubscribedAt

    /**
     * The send whose unsubscribe link or one-click header the person used; the Profile switch writes
     * `settings` here.
     */
    var unsubscribedFromSendId by DigestSubscriptionTable.unsubscribedFromSendId
    var updatedAt by DigestSubscriptionTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DigestSubscriptionTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
