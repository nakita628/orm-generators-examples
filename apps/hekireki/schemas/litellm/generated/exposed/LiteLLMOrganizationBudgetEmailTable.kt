package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object LiteLLMOrganizationBudgetEmailTable : CompositeIdTable("\"LiteLLM_OrganizationBudgetEmail\"") {
    val organizationId =
        reference(
            "organization_id",
            LiteLLMOrganizationTableTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_OrganizationBudgetEmail_organization_id_fkey\"",
        )
    val period = text("period").entityId()
    val percentage = text("percentage").entityId()
    val budgetResetAt = pgTimestamp("budget_reset_at", 3).nullable()
    val spend = double("spend")
    val maxBudget = double("max_budget")
    val pending = array("pending", TextColumnType()).nullable()
    val nextAttemptAt =
        pgTimestamp("next_attempt_at", 3).nullable().databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val attempt = integer("attempt").default(0)
    override val primaryKey = PrimaryKey(organizationId, period, percentage, name = "\"LiteLLM_OrganizationBudgetEmail_pkey\"")

    init {
        addIdColumn(organizationId)
        index("organization_budget_email_due_idx", false, nextAttemptAt, budgetResetAt)
    }
}
