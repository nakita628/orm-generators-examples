package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An organization-level home for contacts, their attribute keys and segments. Workspaces link to one
 * directory (or none); several workspaces can share one.
 *
 * @property name - Required, unique per organization. The 6.3 migration names each directory after its
 * workspace.
 * @property matchingKey - How a contact is matched: email or userId. Chosen at creation, never changed.
 * @property isArchived - An archived directory has no workspaces and keeps its contacts out of view. Only
 * an explicit archive sets it; an active directory may have no workspaces (ADR 0064).
 * @property workspaces - Workspaces that use this directory. Removing or deleting the last one leaves the
 * directory active.
 */
object ContactDirectoryTable : IdTable<String>("\"ContactDirectory\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val name = text("name")
    val matchingKey =
        pgEnum("matchingKey", "\"ContactDirectoryMatchingKey\"", ContactDirectoryMatchingKey.entries, ContactDirectoryMatchingKey::dbName)
    val isArchived = bool("isArchived").default(false)
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"ContactDirectory_organizationId_fkey\"",
        )
    override val primaryKey = PrimaryKey(id, name = "\"ContactDirectory_pkey\"")

    init {
        uniqueIndex("\"ContactDirectory_organizationId_name_key\"", organizationId, name)
    }
}
