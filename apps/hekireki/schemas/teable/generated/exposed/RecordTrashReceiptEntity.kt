package teable.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class RecordTrashReceiptEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<RecordTrashReceiptEntity>(RecordTrashReceiptTable)

    val tableId by RecordTrashReceiptTable.tableId
    val actionId by RecordTrashReceiptTable.actionId
    val deletionId by RecordTrashReceiptTable.deletionId
    val recordId by RecordTrashReceiptTable.recordId
    var outcome by RecordTrashReceiptTable.outcome
    var createdTime by RecordTrashReceiptTable.createdTime
}
