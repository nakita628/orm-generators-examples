package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * The organization copy ledger (staff-access module ADR-002): which source object a copy made
 * which target object from, so a rerun into the same organization adds only what is new.
 */
object StaffAccessCopyLedgerTable : IdTable<String>("\"StaffAccessCopyLedger\"") {
    override val id = text("id").entityId()
    val requestId = text("requestId")
    val sourceOrganizationId = text("sourceOrganizationId")
    val targetOrganizationId = text("targetOrganizationId")
    val kind = text("kind")
    val sourceId = text("sourceId")

    /** Null while the source is reserved and its target is not made yet. */
    val targetId = text("targetId").nullable()
    val sourceProjectId = text("sourceProjectId")
    val targetProjectId = text("targetProjectId").nullable()

    /** Why the made target is short of its source, e.g. a prompt missing later versions. */
    val incomplete = text("incomplete").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"StaffAccessCopyLedger_pkey\"")

    init {
        index("\"StaffAccessCopyLedger_pair_idx\"", false, sourceOrganizationId, targetOrganizationId)
        uniqueIndex("\"StaffAccessCopyLedger_targetOrganizationId_kind_sourceId_key\"", targetOrganizationId, kind, sourceId)
    }
}
