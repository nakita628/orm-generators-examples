package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * A topic an online evaluation's topic clustering found (ADR-262): its name, and the centroid and
 * p95 distance later windows assign by. Kept apart from `Topic`, which the daily clustering owns.
 */
class EvaluationTopicEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EvaluationTopicEntity>(EvaluationTopicTable)

    var projectId by EvaluationTopicTable.projectId
    var monitorId by EvaluationTopicTable.monitorId
    var name by EvaluationTopicTable.name
    var centroid by EvaluationTopicTable.centroid
    var p95Distance by EvaluationTopicTable.p95Distance
    var embeddingsModel by EvaluationTopicTable.embeddingsModel
    var createdAt by EvaluationTopicTable.createdAt
}
