package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class LiteLLMProviderDailyBilledSpendEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<LiteLLMProviderDailyBilledSpendEntity>(LiteLLMProviderDailyBilledSpendTable)

    val provider by LiteLLMProviderDailyBilledSpendTable.provider
    val date by LiteLLMProviderDailyBilledSpendTable.date
    var billedSpend by LiteLLMProviderDailyBilledSpendTable.billedSpend
    var scope by LiteLLMProviderDailyBilledSpendTable.scope
    var fetchedAt by LiteLLMProviderDailyBilledSpendTable.fetchedAt
}
