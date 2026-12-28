package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * One window of a batch-level online evaluation: what it matched and sent, and how it ended
 * (ADR-261). The window's end identifies it; a row is claimed before the window runs.
 */
object OnlineEvaluationBatchWindowTable : IdTable<String>("\"OnlineEvaluationBatchWindow\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val monitorId = text("monitorId")
    val periodStart = pgTimestamp("periodStart", 3)
    val periodEnd = pgTimestamp("periodEnd", 3)

    /** running, judged, capped, limited, failed or crashed */
    val status = text("status")
    val matched = integer("matched").default(0)
    val sent = integer("sent").default(0)
    val error = text("error").nullable()
    val startedAt = pgTimestamp("startedAt", 3)
    val finishedAt = pgTimestamp("finishedAt", 3).nullable()

    /** When the batch clock recorded that the window's results settled (ADR-263) */
    val reportedAt = pgTimestamp("reportedAt", 3).nullable()

    /** Its late traces are judged up to this time (ADR-261); null on an older release's window */
    val lateReadAt = pgTimestamp("lateReadAt", 3).nullable()

    /** The late traces, or their conversations, that matched and sent already count (ADR-261) */
    val lateItems = array("lateItems", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }

    /** The last trace a full read of its late traces reached, and when the read began (ADR-261) */
    val lateAfterTraceId = text("lateAfterTraceId").nullable()
    val lateSinceAt = pgTimestamp("lateSinceAt", 3).nullable()

    /** Whether its items are conversations; null on an older release's window: traces */
    val byConversation = bool("byConversation").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"OnlineEvaluationBatchWindow_pkey\"")

    init {
        index("\"OnlineEvaluationBatchWindow_monitorId_periodEnd_idx\"", false, monitorId, periodEnd)
        uniqueIndex("\"OnlineEvaluationBatchWindow_projectId_monitorId_periodEnd_key\"", projectId, monitorId, periodEnd)
    }
}
