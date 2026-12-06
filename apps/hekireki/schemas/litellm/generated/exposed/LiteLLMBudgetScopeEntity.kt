package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class LiteLLMBudgetScopeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, LiteLLMBudgetScopeEntity>(LiteLLMBudgetScopeTable)

    var budgetId by LiteLLMBudgetScopeTable.budgetId
    var anchorType by LiteLLMBudgetScopeTable.anchorType
    var anchorId by LiteLLMBudgetScopeTable.anchorId
    var match by LiteLLMBudgetScopeTable.match
    var groupBy by LiteLLMBudgetScopeTable.groupBy
    var createdAt by LiteLLMBudgetScopeTable.createdAt
    var createdBy by LiteLLMBudgetScopeTable.createdBy
    var updatedAt by LiteLLMBudgetScopeTable.updatedAt
    var updatedBy by LiteLLMBudgetScopeTable.updatedBy
    var budget by LiteLLMBudgetTableEntity referencedOn LiteLLMBudgetScopeTable.budgetId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(LiteLLMBudgetScopeTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
