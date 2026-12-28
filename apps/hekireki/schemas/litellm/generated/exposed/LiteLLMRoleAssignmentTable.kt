package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object LiteLLMRoleAssignmentTable : CompositeIdTable("\"LiteLLM_RoleAssignment\"") {
    val userId =
        reference(
            "user_id",
            LiteLLMUserTableTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_RoleAssignment_user_id_fkey\"",
        )
    val roleId = text("role_id").entityId()
    val assignedBy = text("assigned_by")
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(userId, roleId, name = "\"LiteLLM_RoleAssignment_pkey\"")

    init {
        addIdColumn(userId)
        index("\"LiteLLM_RoleAssignment_role_id_idx\"", false, roleId)
    }
}
