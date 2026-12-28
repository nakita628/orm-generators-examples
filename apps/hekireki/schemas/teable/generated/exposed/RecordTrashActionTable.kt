package teable.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import org.jetbrains.exposed.v1.json.jsonb

object RecordTrashActionTable : CompositeIdTable("record_trash_action") {
    val tableId = text("table_id").entityId()
    val id1 = text("id").entityId()
    val sequence = long("sequence").autoIncrement()
    val kind = text("kind")
    val actorId = text("actor_id")
    val windowId = text("window_id").nullable()
    val state = text("state")
    val fence = text("fence").nullable()
    val leaseUntil = pgTimestamp("lease_until", 3).nullable()
    val finishedAt = pgTimestamp("finished_at", 3).nullable()
    val result = jsonb<String>("result", { it }, { it }).nullable()
    override val primaryKey = PrimaryKey(tableId, id1, name = "record_trash_action_pkey")

    init {
        index("record_trash_action_table_id_state_sequence_idx", false, tableId, state, sequence)
    }
}
