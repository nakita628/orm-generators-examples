package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/** The online evaluations a member lets a stronger model judge again; no row means off (ADR-283). */
object EvaluationAuditSwitchTable : IdTable<String>("\"EvaluationAuditSwitch\"") {
    override val id = text("monitorId").entityId()
    val projectId = text("projectId")
    val enabledById = text("enabledById")
    val enabledAt = pgTimestamp("enabledAt", 3)
    override val primaryKey = PrimaryKey(id, name = "\"EvaluationAuditSwitch_pkey\"")
}
