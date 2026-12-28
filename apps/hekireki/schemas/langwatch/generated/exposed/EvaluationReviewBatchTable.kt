package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb

/**
 * One batch of an online evaluation's results that people reviewed, and what each of them said
 * (ADR-283). It holds ids and the answers given, never trace text.
 */
object EvaluationReviewBatchTable : IdTable<String>("\"EvaluationReviewBatch\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val monitorId = text("monitorId")

    /** The evaluator version every result in the batch was judged with; null when it has none */
    val evaluatorVersion = integer("evaluatorVersion").nullable()

    /** [{ evaluationId, traceId, passed, score, label }] */
    val items = jsonb<String>("items", { it }, { it })

    /** By evaluation id: { outcome, userId, annotationId, at } */
    val reviews = jsonb<String>("reviews", { it }, { it }).default("{}")
    val createdById = text("createdById")
    val createdAt = pgTimestamp("createdAt", 3)
    val closedAt = pgTimestamp("closedAt", 3).nullable()

    /** The monitor's id while the batch is open and null after, so only one is open at a time */
    val openMonitorId = text("openMonitorId").nullable().uniqueIndex("\"EvaluationReviewBatch_openMonitorId_key\"")
    override val primaryKey = PrimaryKey(id, name = "\"EvaluationReviewBatch_pkey\"")

    init {
        index("\"EvaluationReviewBatch_projectId_monitorId_closedAt_idx\"", false, projectId, monitorId, closedAt)
    }
}
