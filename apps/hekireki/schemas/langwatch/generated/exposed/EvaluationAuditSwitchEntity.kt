package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** The online evaluations a member lets a stronger model judge again; no row means off (ADR-283). */
class EvaluationAuditSwitchEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EvaluationAuditSwitchEntity>(EvaluationAuditSwitchTable)

    var projectId by EvaluationAuditSwitchTable.projectId
    var enabledById by EvaluationAuditSwitchTable.enabledById
    var enabledAt by EvaluationAuditSwitchTable.enabledAt
}
