package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

object GatewayModelAccessPolicyTable : IdTable<String>("gateway_model_access_policies") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId =
        reference(
            "organization_id",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_model_access_policies_organization_id_fkey",
        )
    val name = text("name")
    val allowedModels = jsonb<String>("allowed_models", { it }, { it }).default("[]")
    val onlyPricedModels = bool("only_priced_models").default(false)
    val allowFastMode = bool("allow_fast_mode").default(true)
    val maxReasoningLevel =
        pgEnum("max_reasoning_level", "\"GatewayReasoningLevel\"", GatewayReasoningLevel.entries, GatewayReasoningLevel::dbName).nullable()
    val createdBy =
        optReference(
            "created_by",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_model_access_policies_created_by_fkey",
        )
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "gateway_model_access_policies_pkey")

    init {
        index("gateway_model_access_policies_organization_id_idx", false, organizationId)
        uniqueIndex("gateway_model_access_policies_organization_id_name_key", organizationId, name)
    }
}
