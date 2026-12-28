package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * An organization's move between ClickHouse servers, owned by process-stores: one row per
 * organization that ever moved. Which server serves it is `Organization.privateClickHouseLabel`.
 * Spec: specs/private-dataplane/clickhouse-live-switch.feature.
 */
class ClickHouseServerMoveEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ClickHouseServerMoveEntity>(ClickHouseServerMoveTable)

    /** The label of the staged route the organization moves to or back from. */
    var label by ClickHouseServerMoveTable.label

    /** Grows with every change, so a process reports exactly the state it follows. */
    var number by ClickHouseServerMoveTable.number

    /** open | held */
    var phase by ClickHouseServerMoveTable.phase

    /** When the hold began, and when any reader opens it again unless its driver renews it. */
    var heldSince by ClickHouseServerMoveTable.heldSince
    var heldUntil by ClickHouseServerMoveTable.heldUntil

    /** The database of aliases its writes go through; null while no move is prepared. */
    var writeDatabase by ClickHouseServerMoveTable.writeDatabase

    /** On a managed server, which has no alias tables: the role its writes name instead. */
    var writeRole by ClickHouseServerMoveTable.writeRole

    /** The role its writes name once a hold ran out, while the user's default role is closed. */
    var returnRole by ClickHouseServerMoveTable.returnRole

    /** out | back: the way `copiedSince` was copied, kept when a move is undone; null once switched. */
    var direction by ClickHouseServerMoveTable.direction

    /** Why the state last changed, for the operator who reads it. */
    var note by ClickHouseServerMoveTable.note

    /** Every row written before this is on the other server; null until a full copy ended. */
    var copiedSince by ClickHouseServerMoveTable.copiedSince
    var createdAt by ClickHouseServerMoveTable.createdAt
    var updatedAt by ClickHouseServerMoveTable.updatedAt
}
