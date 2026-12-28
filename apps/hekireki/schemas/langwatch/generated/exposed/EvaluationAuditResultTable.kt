package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * One result of an online evaluation judged again by a stronger model (ADR-283). It is never a row
 * of evaluation_runs, so nothing a customer reads as a result changes. Erased with its trace.
 */
object EvaluationAuditResultTable : IdTable<String>("\"EvaluationAuditResult\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val monitorId = text("monitorId")

    /** The stored result that was judged again */
    val evaluationId = text("evaluationId")
    val traceId = text("traceId")
    val evaluatorVersion = integer("evaluatorVersion").nullable()
    val model = text("model")

    /** The UTC day it was judged again, YYYY-MM-DD */
    val day = text("day")

    /** agrees | differs | not_compared */
    val agreement = text("agreement")
    val passed = bool("passed").nullable()
    val label = text("label").nullable()
    val error = text("error").nullable()
    val costUsd = double("costUsd").nullable()
    val createdAt = pgTimestamp("createdAt", 3)
    override val primaryKey = PrimaryKey(id, name = "\"EvaluationAuditResult_pkey\"")

    init {
        index("\"EvaluationAuditResult_projectId_traceId_idx\"", false, projectId, traceId)
        index("\"EvaluationAuditResult_projectId_monitorId_createdAt_idx\"", false, projectId, monitorId, createdAt)
        index("\"EvaluationAuditResult_createdAt_idx\"", false, createdAt)
        uniqueIndex("\"EvaluationAuditResult_projectId_evaluationId_key\"", projectId, evaluationId)
    }
}
