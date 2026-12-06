package rallly.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A person outside the space that its members invite to polls. One row per
 * address per space: the address book belongs to the space, not to the
 * member who added the contact.
 */
class ContactEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ContactEntity>(ContactTable)

    var spaceId by ContactTable.spaceId
    var email by ContactTable.email
    var name by ContactTable.name

    /** How the contact came to exist (`manual`, `import`, `invite`, `response`); validated by the feature schema, not a DB enum, so the vocabulary grows without migrations */
    var source by ContactTable.source1

    /** The member whose action created the contact. Attribution only, never a visibility scope; cleared when that member's account is deleted so the contact outlives them */
    var createdById by ContactTable.createdById
    var createdAt by ContactTable.createdAt
    var updatedAt by ContactTable.updatedAt
    var space by SpaceEntity referencedOn ContactTable.spaceId
    var createdBy by UserEntity optionalReferencedOn ContactTable.createdById
    val groups by ContactGroupMemberEntity referrersOn ContactGroupMemberTable.contactId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ContactTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
