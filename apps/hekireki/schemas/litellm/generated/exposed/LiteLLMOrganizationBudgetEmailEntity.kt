package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class LiteLLMOrganizationBudgetEmailEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<LiteLLMOrganizationBudgetEmailEntity>(LiteLLMOrganizationBudgetEmailTable)

    val organizationId by LiteLLMOrganizationBudgetEmailTable.organizationId
    val period by LiteLLMOrganizationBudgetEmailTable.period
    val percentage by LiteLLMOrganizationBudgetEmailTable.percentage
    var budgetResetAt by LiteLLMOrganizationBudgetEmailTable.budgetResetAt
    var spend by LiteLLMOrganizationBudgetEmailTable.spend
    var maxBudget by LiteLLMOrganizationBudgetEmailTable.maxBudget
    var pending by LiteLLMOrganizationBudgetEmailTable.pending
    var nextAttemptAt by LiteLLMOrganizationBudgetEmailTable.nextAttemptAt
    var attempt by LiteLLMOrganizationBudgetEmailTable.attempt
    val organization by LiteLLMOrganizationTableEntity referencedOn LiteLLMOrganizationBudgetEmailTable.organizationId
}
