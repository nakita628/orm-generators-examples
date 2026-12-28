package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/** What one daily check of an online evaluation counted (ADR-283): never a trace id or text. */
object EvaluationReviewCheckTable : IdTable<String>("\"EvaluationReviewCheck\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val monitorId = text("monitorId")

    /** thumbs | rejudge */
    val kind = text("kind")

    /** The UTC day it ran, YYYY-MM-DD */
    val day = text("day")

    /** The evaluator version it checked; null when the evaluation has none */
    val evaluatorVersion = integer("evaluatorVersion").nullable()
    val compared = integer("compared")
    val agreed = integer("agreed")

    /** Why judging again ended early: budget | errors | no_model | no_results */
    val note = text("note").nullable()
    val createdAt = pgTimestamp("createdAt", 3)
    override val primaryKey = PrimaryKey(id, name = "\"EvaluationReviewCheck_pkey\"")

    init {
        index("\"EvaluationReviewCheck_createdAt_idx\"", false, createdAt)
        uniqueIndex("\"EvaluationReviewCheck_monitorId_kind_day_key\"", monitorId, kind, day)
    }
}
