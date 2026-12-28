package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One batch of an online evaluation's results that people reviewed, and what each of them said
 * (ADR-283). It holds ids and the answers given, never trace text.
 */
class EvaluationReviewBatchEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EvaluationReviewBatchEntity>(EvaluationReviewBatchTable)

    var projectId by EvaluationReviewBatchTable.projectId
    var monitorId by EvaluationReviewBatchTable.monitorId

    /** The evaluator version every result in the batch was judged with; null when it has none */
    var evaluatorVersion by EvaluationReviewBatchTable.evaluatorVersion

    /** [{ evaluationId, traceId, passed, score, label }] */
    var items by EvaluationReviewBatchTable.items

    /** By evaluation id: { outcome, userId, annotationId, at } */
    var reviews by EvaluationReviewBatchTable.reviews
    var createdById by EvaluationReviewBatchTable.createdById
    var createdAt by EvaluationReviewBatchTable.createdAt
    var closedAt by EvaluationReviewBatchTable.closedAt

    /** The monitor's id while the batch is open and null after, so only one is open at a time */
    var openMonitorId by EvaluationReviewBatchTable.openMonitorId
}
