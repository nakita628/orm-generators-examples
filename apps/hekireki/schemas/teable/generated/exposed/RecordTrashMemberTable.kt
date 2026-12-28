package teable.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object RecordTrashMemberTable : CompositeIdTable("record_trash_member") {
    val operationId =
        reference(
            "operation_id",
            TableTrashTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "record_trash_member_operation_id_fkey",
        )
    val recordId = text("record_id").entityId()
    val tableId = text("table_id")
    val createdTime = pgTimestamp("created_time", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(operationId, recordId, name = "record_trash_member_pkey")

    init {
        addIdColumn(operationId)
        index("record_trash_member_table_id_record_id_idx", false, tableId, recordId)
    }
}
