package rallly.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class ContactGroupEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ContactGroupEntity>(ContactGroupTable)

    var spaceId by ContactGroupTable.spaceId
    var name by ContactGroupTable.name
    var createdAt by ContactGroupTable.createdAt
    var updatedAt by ContactGroupTable.updatedAt
    var space by SpaceEntity referencedOn ContactGroupTable.spaceId
    val members by ContactGroupMemberEntity referrersOn ContactGroupMemberTable.groupId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ContactGroupTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
