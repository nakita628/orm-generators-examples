package rallly.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class ContactGroupMemberEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<ContactGroupMemberEntity>(ContactGroupMemberTable)

    val groupId by ContactGroupMemberTable.groupId
    val contactId by ContactGroupMemberTable.contactId
    var createdAt by ContactGroupMemberTable.createdAt
    val group by ContactGroupEntity referencedOn ContactGroupMemberTable.groupId
    val contact by ContactEntity referencedOn ContactGroupMemberTable.contactId
}
