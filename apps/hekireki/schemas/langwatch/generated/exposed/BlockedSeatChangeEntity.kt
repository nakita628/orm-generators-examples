package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * A seat change billing refused because the organization held two live subscriptions,
 * kept until the admin who tried is told once that billing works again.
 */
class BlockedSeatChangeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, BlockedSeatChangeEntity>(BlockedSeatChangeTable)

    var organizationId by BlockedSeatChangeTable.organizationId
    var userId by BlockedSeatChangeTable.userId

    /** What was tried: { kind: "role_change", memberName, role } or { kind: "seat_purchase", seats }. */
    var attempt by BlockedSeatChangeTable.attempt

    /** The seats the change needs beyond the plan's current ones. */
    var seats by BlockedSeatChangeTable.seats
    var createdAt by BlockedSeatChangeTable.createdAt

    /** When the admin was emailed; null while the change still waits. */
    var notifiedAt by BlockedSeatChangeTable.notifiedAt
}
