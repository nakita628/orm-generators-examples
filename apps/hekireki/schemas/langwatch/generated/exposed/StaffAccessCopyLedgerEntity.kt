package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * The organization copy ledger (staff-access module ADR-002): which source object a copy made
 * which target object from, so a rerun into the same organization adds only what is new.
 */
class StaffAccessCopyLedgerEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, StaffAccessCopyLedgerEntity>(StaffAccessCopyLedgerTable)

    var requestId by StaffAccessCopyLedgerTable.requestId
    var sourceOrganizationId by StaffAccessCopyLedgerTable.sourceOrganizationId
    var targetOrganizationId by StaffAccessCopyLedgerTable.targetOrganizationId
    var kind by StaffAccessCopyLedgerTable.kind
    var sourceId by StaffAccessCopyLedgerTable.sourceId

    /** Null while the source is reserved and its target is not made yet. */
    var targetId by StaffAccessCopyLedgerTable.targetId
    var sourceProjectId by StaffAccessCopyLedgerTable.sourceProjectId
    var targetProjectId by StaffAccessCopyLedgerTable.targetProjectId

    /** Why the made target is short of its source, e.g. a prompt missing later versions. */
    var incomplete by StaffAccessCopyLedgerTable.incomplete
    var createdAt by StaffAccessCopyLedgerTable.createdAt
}
