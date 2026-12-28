package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * PII redaction model usage per UTC day, organization, use ("trace_masking", "evaluator") and
 * outcome, owned by data-privacy: batches, texts, characters, model calls and held repeats.
 * The free columns sum its unpriced calls: billable characters, and what they cost LangWatch.
 */
object PiiRedactionDailyUsageTable : CompositeIdTable("\"PiiRedactionDailyUsage\"") {
    val day = pgDate("day").entityId()
    val organizationId = text("organizationId").entityId()
    val use = text("use").entityId()
    val outcome = text("outcome").entityId()
    val batches = integer("batches").default(0)
    val texts = long("texts").default(0L)
    val characters = long("characters").default(0L)
    val calls = long("calls").default(0L)
    val heldTexts = long("heldTexts").default(0L)
    val heldCalls = long("heldCalls").default(0L)
    val oversizedBatches = integer("oversizedBatches").default(0)
    val freeCharacters = long("freeCharacters").default(0L)
    val freeCostNanoUsd = long("freeCostNanoUsd").default(0L)
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(day, organizationId, use, outcome, name = "\"PiiRedactionDailyUsage_pkey\"")
}
