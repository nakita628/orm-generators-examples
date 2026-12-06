package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object GatewayModelAccessPolicyAssignmentTable : IdTable<String>("gateway_model_access_policy_assignments") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val policyId =
        reference(
            "policy_id",
            GatewayModelAccessPolicyTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_model_access_policy_assignments_policy_id_fkey",
        )
    val organizationId =
        reference(
            "organization_id",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_model_access_policy_assignments_organization_id_fkey",
        )
    val scope =
        pgEnum(
            "scope",
            "\"GatewayModelAccessAssignmentScope\"",
            GatewayModelAccessAssignmentScope.entries,
            GatewayModelAccessAssignmentScope::dbName,
        )
    val apiKeyId =
        optReference(
            "api_key_id",
            ApiKeyTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_model_access_policy_assignments_api_key_id_fkey",
        )
    val userId =
        optReference(
            "user_id",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_model_access_policy_assignments_user_id_fkey",
        )
    val groupId =
        optReference(
            "group_id",
            GroupTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_model_access_policy_assignments_group_id_fkey",
        )
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "gateway_model_access_policy_assignments_pkey")

    init {
        index("gateway_model_access_policy_assignments_org_policy_idx", false, organizationId, policyId)
    }
}
