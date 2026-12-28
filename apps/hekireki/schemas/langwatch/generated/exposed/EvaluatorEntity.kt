package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class EvaluatorEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EvaluatorEntity>(EvaluatorTable)

    var projectId by EvaluatorTable.projectId
    var name by EvaluatorTable.name
    var slug by EvaluatorTable.slug
    var type by EvaluatorTable.type
    var config by EvaluatorTable.config

    /** How the evaluator judges (evaluatorEngineSchema, ADR-234); null until a write records it. */
    var engine by EvaluatorTable.engine
    var workflowId by EvaluatorTable.workflowId

    /** The workflow version a workflow evaluator runs; null runs the published one. */
    var workflowVersionId by EvaluatorTable.workflowVersionId
    var copiedFromEvaluatorId by EvaluatorTable.copiedFromEvaluatorId

    /** The shipped template this evaluator was made from and its version (ADR-265); never re-synced. */
    var templateId by EvaluatorTable.templateId
    var templateVersion by EvaluatorTable.templateVersion
    var archivedAt by EvaluatorTable.archivedAt
    var createdAt by EvaluatorTable.createdAt
    var updatedAt by EvaluatorTable.updatedAt
    var createdById by EvaluatorTable.createdById
    var updatedById by EvaluatorTable.updatedById

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(EvaluatorTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
