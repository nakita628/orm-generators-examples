package teable.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class RecordTrashMemberEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<RecordTrashMemberEntity>(RecordTrashMemberTable)

    val operationId by RecordTrashMemberTable.operationId
    val recordId by RecordTrashMemberTable.recordId
    var tableId by RecordTrashMemberTable.tableId
    var createdTime by RecordTrashMemberTable.createdTime
    val operation by TableTrashEntity referencedOn RecordTrashMemberTable.operationId
}
