package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class FacetEvaluatorOutputConfigEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, FacetEvaluatorOutputConfigEntity>(FacetEvaluatorOutputConfigTable)

    val evaluator by EvaluatorEntity referencedOn FacetEvaluatorOutputConfigTable.id
    var projectId by FacetEvaluatorOutputConfigTable.projectId
    var project by ProjectEntity referencedOn FacetEvaluatorOutputConfigTable.projectId
    var clustering by FacetEvaluatorOutputConfigTable.clustering
    var display by FacetEvaluatorOutputConfigTable.display
    var createdAt by FacetEvaluatorOutputConfigTable.createdAt
    var updatedAt by FacetEvaluatorOutputConfigTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(FacetEvaluatorOutputConfigTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
