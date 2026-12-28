package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * An admin asked for overseer access to the organization's personal projects (modules/organization/
 * specs/overseer-access-request.feature). One row per organization; it never turns access on.
 */
object OverseerAccessRequestTable : IdTable<String>("\"OverseerAccessRequest\"") {
    override val id = text("organizationId").entityId()
    val requestedByUserId = text("requestedByUserId")
    val reason = text("reason").nullable()
    val requestedAt = pgTimestamp("requestedAt", 3)

    /** When LangWatch staff were told; null while they were not. */
    val staffNotifiedAt = pgTimestamp("staffNotifiedAt", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "\"OverseerAccessRequest_pkey\"")
}
