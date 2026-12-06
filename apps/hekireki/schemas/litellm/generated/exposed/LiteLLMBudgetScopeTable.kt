package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object LiteLLMBudgetScopeTable : IdTable<String>("\"LiteLLM_BudgetScope\"") {
    override val id = text("scope_id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val budgetId =
        reference(
            "budget_id",
            LiteLLMBudgetTableTable,
            onDelete = ReferenceOption.RESTRICT,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_BudgetScope_budget_id_fkey\"",
        )
    val anchorType = text("anchor_type")
    val anchorId = text("anchor_id")
    val match = jsonb<String>("match", { it }, { it })
    val groupBy = array("group_by", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val createdBy = text("created_by")
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedBy = text("updated_by")
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_BudgetScope_pkey\"")

    init {
        index("\"LiteLLM_BudgetScope_anchor_type_anchor_id_idx\"", false, anchorType, anchorId)
        index("\"LiteLLM_BudgetScope_budget_id_idx\"", false, budgetId)
    }
}
