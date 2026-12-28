package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One result of an online evaluation judged again by a stronger model (ADR-283). It is never a row
 * of evaluation_runs, so nothing a customer reads as a result changes. Erased with its trace.
 */
class EvaluationAuditResultEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EvaluationAuditResultEntity>(EvaluationAuditResultTable)

    var projectId by EvaluationAuditResultTable.projectId
    var monitorId by EvaluationAuditResultTable.monitorId

    /** The stored result that was judged again */
    var evaluationId by EvaluationAuditResultTable.evaluationId
    var traceId by EvaluationAuditResultTable.traceId
    var evaluatorVersion by EvaluationAuditResultTable.evaluatorVersion
    var model by EvaluationAuditResultTable.model

    /** The UTC day it was judged again, YYYY-MM-DD */
    var day by EvaluationAuditResultTable.day

    /** agrees | differs | not_compared */
    var agreement by EvaluationAuditResultTable.agreement
    var passed by EvaluationAuditResultTable.passed
    var label by EvaluationAuditResultTable.label
    var error by EvaluationAuditResultTable.error
    var costUsd by EvaluationAuditResultTable.costUsd
    var createdAt by EvaluationAuditResultTable.createdAt
}
