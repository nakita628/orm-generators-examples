package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import java.time.Instant
import java.time.temporal.ChronoUnit

class StoredObjectOwnerEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<StoredObjectOwnerEntity>(StoredObjectOwnerTable)

    val tenantId by StoredObjectOwnerTable.tenantId
    val objectId by StoredObjectOwnerTable.objectId
    val ownerKind by StoredObjectOwnerTable.ownerKind
    val ownerId by StoredObjectOwnerTable.ownerId
    var retainUntil by StoredObjectOwnerTable.retainUntil
    var createdAt by StoredObjectOwnerTable.createdAt
    var updatedAt by StoredObjectOwnerTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(StoredObjectOwnerTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
