package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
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
class ContactDirectoryEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ContactDirectoryEntity>(ContactDirectoryTable)

    var createdAt by ContactDirectoryTable.createdAt
    var updatedAt by ContactDirectoryTable.updatedAt
    var name by ContactDirectoryTable.name
    var matchingKey by ContactDirectoryTable.matchingKey
    var isArchived by ContactDirectoryTable.isArchived
    var organizationId by ContactDirectoryTable.organizationId
    var organization by OrganizationEntity referencedOn ContactDirectoryTable.organizationId
    val workspaces by WorkspaceEntity optionalReferrersOn WorkspaceTable.contactDirectoryId
    val contacts by ContactEntity optionalReferrersOn ContactTable.directoryId
    val attributeKeys by ContactAttributeKeyEntity optionalReferrersOn ContactAttributeKeyTable.directoryId
    val segments by SegmentEntity optionalReferrersOn SegmentTable.directoryId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ContactDirectoryTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
