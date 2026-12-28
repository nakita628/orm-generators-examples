package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** What one daily check of an online evaluation counted (ADR-283): never a trace id or text. */
class EvaluationReviewCheckEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EvaluationReviewCheckEntity>(EvaluationReviewCheckTable)

    var projectId by EvaluationReviewCheckTable.projectId
    var monitorId by EvaluationReviewCheckTable.monitorId

    /** thumbs | rejudge */
    var kind by EvaluationReviewCheckTable.kind

    /** The UTC day it ran, YYYY-MM-DD */
    var day by EvaluationReviewCheckTable.day

    /** The evaluator version it checked; null when the evaluation has none */
    var evaluatorVersion by EvaluationReviewCheckTable.evaluatorVersion
    var compared by EvaluationReviewCheckTable.compared
    var agreed by EvaluationReviewCheckTable.agreed

    /** Why judging again ended early: budget | errors | no_model | no_results */
    var note by EvaluationReviewCheckTable.note
    var createdAt by EvaluationReviewCheckTable.createdAt
}
