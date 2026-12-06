package rallly.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A person outside the space that its members invite to polls. One row per
 * address per space: the address book belongs to the space, not to the
 * member who added the contact.
 */
object ContactTable : IdTable<String>("contacts") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val spaceId =
        reference(
            "space_id",
            SpaceTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "contacts_space_id_fkey",
        )
    val email = pgCitext("email")
    val name = text("name").nullable()

    /** How the contact came to exist (`manual`, `import`, `invite`, `response`); validated by the feature schema, not a DB enum, so the vocabulary grows without migrations */
    val source1 = text("source")

    /** The member whose action created the contact. Attribution only, never a visibility scope; cleared when that member's account is deleted so the contact outlives them */
    val createdById =
        optReference(
            "created_by_id",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "contacts_created_by_id_fkey",
        )
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "contacts_pkey")

    init {
        index("contacts_created_by_id_idx", false, createdById)
        uniqueIndex("contacts_space_id_email_key", spaceId, email)
    }
}
