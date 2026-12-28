package teable.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/**
 * Durable ownership evidence for one in-flight v1 provisioning attempt.
 * A stale row is the only proof the reconciler accepts that the writer which
 * left a resource `pending` is gone; a `pending` resource without one has an
 * unknown owner and is never converged automatically.
 */
class ProvisionAttemptEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<ProvisionAttemptEntity>(ProvisionAttemptTable)

    val resourceType by ProvisionAttemptTable.resourceType
    val resourceId by ProvisionAttemptTable.resourceId
    var baseId by ProvisionAttemptTable.baseId
    var attemptId by ProvisionAttemptTable.attemptId
    var owner by ProvisionAttemptTable.owner
    var startedTime by ProvisionAttemptTable.startedTime
    var heartbeatTime by ProvisionAttemptTable.heartbeatTime
}
