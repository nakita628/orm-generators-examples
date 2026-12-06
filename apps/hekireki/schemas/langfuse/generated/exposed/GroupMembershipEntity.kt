package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class GroupMembershipEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GroupMembershipEntity>(GroupMembershipTable)

    var groupId by GroupMembershipTable.groupId
    var group by GroupEntity referencedOn GroupMembershipTable.groupId
    var orgMembershipId by GroupMembershipTable.orgMembershipId
    var organizationMembership by OrganizationMembershipEntity referencedOn GroupMembershipTable.orgMembershipId
    var createdAt by GroupMembershipTable.createdAt
}
