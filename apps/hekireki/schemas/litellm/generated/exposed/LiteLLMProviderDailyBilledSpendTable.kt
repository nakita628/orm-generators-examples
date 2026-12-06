package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object LiteLLMProviderDailyBilledSpendTable : CompositeIdTable("\"LiteLLM_ProviderDailyBilledSpend\"") {
    val provider = text("provider").entityId()
    val date = text("date").entityId()
    val billedSpend = double("billed_spend")
    val scope = text("scope")
    val fetchedAt = pgTimestamp("fetched_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(provider, date, name = "\"LiteLLM_ProviderDailyBilledSpend_pkey\"")
}
