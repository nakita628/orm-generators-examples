package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * An admin asked for overseer access to the organization's personal projects (modules/organization/
 * specs/overseer-access-request.feature). One row per organization; it never turns access on.
 */
class OverseerAccessRequestEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, OverseerAccessRequestEntity>(OverseerAccessRequestTable)

    var requestedByUserId by OverseerAccessRequestTable.requestedByUserId
    var reason by OverseerAccessRequestTable.reason
    var requestedAt by OverseerAccessRequestTable.requestedAt

    /** When LangWatch staff were told; null while they were not. */
    var staffNotifiedAt by OverseerAccessRequestTable.staffNotifiedAt
}
