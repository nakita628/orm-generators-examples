package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object GroupMembershipTable : IdTable<String>("group_memberships") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val groupId =
        reference(
            "group_id",
            GroupTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "group_memberships_group_id_fkey",
        )
    val orgMembershipId =
        reference(
            "org_membership_id",
            OrganizationMembershipTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "group_memberships_org_membership_id_fkey",
        )
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "group_memberships_pkey")

    init {
        index("group_memberships_org_membership_id_idx", false, orgMembershipId)
        uniqueIndex("group_memberships_group_id_org_membership_id_key", groupId, orgMembershipId)
    }
}
