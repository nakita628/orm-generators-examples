package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class EncryptionKeyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EncryptionKeyEntity>(EncryptionKeyTable)

    var createdAt by EncryptionKeyTable.createdAt
    var updatedAt by EncryptionKeyTable.updatedAt
    var version by EncryptionKeyTable.version
    var wrappedKey by EncryptionKeyTable.wrappedKey
    var provider by EncryptionKeyTable.provider
    var kekRef by EncryptionKeyTable.kekRef
    var status by EncryptionKeyTable.status

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(EncryptionKeyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
