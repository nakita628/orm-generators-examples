package teable.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class RecordTrashActionEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<RecordTrashActionEntity>(RecordTrashActionTable)

    val tableId by RecordTrashActionTable.tableId
    val id1 by RecordTrashActionTable.id1
    var sequence by RecordTrashActionTable.sequence
    var kind by RecordTrashActionTable.kind
    var actorId by RecordTrashActionTable.actorId
    var windowId by RecordTrashActionTable.windowId
    var state by RecordTrashActionTable.state
    var fence by RecordTrashActionTable.fence
    var leaseUntil by RecordTrashActionTable.leaseUntil
    var finishedAt by RecordTrashActionTable.finishedAt
    var result by RecordTrashActionTable.result
}
