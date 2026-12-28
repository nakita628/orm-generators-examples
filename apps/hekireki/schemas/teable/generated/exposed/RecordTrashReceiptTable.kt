package teable.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object RecordTrashReceiptTable : CompositeIdTable("record_trash_receipt") {
    val tableId = text("table_id").entityId()
    val actionId = text("action_id").entityId()
    val deletionId = text("deletion_id").entityId()
    val recordId = text("record_id").entityId()
    val outcome = text("outcome")
    val createdTime = pgTimestamp("created_time", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(tableId, actionId, recordId, deletionId, name = "record_trash_receipt_pkey")

    init {
        index("record_trash_receipt_record_id_idx", false, recordId, indexType = "hash")
    }
}
