package rallly.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object ContactGroupMemberTable : CompositeIdTable("contact_group_members") {
    val groupId =
        reference(
            "group_id",
            ContactGroupTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "contact_group_members_group_id_fkey",
        )
    val contactId =
        reference(
            "contact_id",
            ContactTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "contact_group_members_contact_id_fkey",
        )
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(groupId, contactId, name = "contact_group_members_pkey")

    init {
        addIdColumn(groupId)
        addIdColumn(contactId)
        index("contact_group_members_contact_id_idx", false, contactId)
    }
}
