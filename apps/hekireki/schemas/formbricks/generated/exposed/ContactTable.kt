package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Represents a person or user who can receive and respond to surveys.
 * Contacts belong to a contact directory and can have multiple attributes and responses.
 *
 * @property id - Unique identifier for the contact
 * @property directory - The contact directory this contact belongs to
 * @property workspace - The workspace the contact was created from; never used for lookup or access
 * @property responses - Survey responses from this contact
 * @property attributes - Custom attributes associated with this contact
 * @property displays - Record of surveys shown to this contact
 */
object ContactTable : IdTable<String>("\"Contact\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val workspaceId =
        optReference(
            "workspaceId",
            WorkspaceTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Contact_workspaceId_fkey\"",
        )
    val directoryId =
        optReference(
            "directoryId",
            ContactDirectoryTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Contact_directoryId_fkey\"",
        )
    override val primaryKey = PrimaryKey(id, name = "\"Contact_pkey\"")

    init {
        index("\"Contact_workspaceId_idx\"", false, workspaceId)
        index("\"Contact_directoryId_idx\"", false, directoryId)
        index("\"Contact_directoryId_created_at_id_idx\"", false, directoryId, createdAt, id)
    }
}
