package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object StoredObjectOwnerTable : CompositeIdTable("\"StoredObjectOwner\"") {
    val tenantId = text("tenantId").entityId()
    val objectId = text("objectId").entityId()
    val ownerKind = text("ownerKind").entityId()
    val ownerId = text("ownerId").entityId()
    val retainUntil = pgTimestamp("retainUntil", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3)
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(tenantId, objectId, ownerKind, ownerId, name = "\"StoredObjectOwner_pkey\"")

    init {
        index("\"StoredObjectOwner_retainUntil_idx\"", false, retainUntil)
        index("\"StoredObjectOwner_tenantId_objectId_idx\"", false, tenantId, objectId)
    }
}
