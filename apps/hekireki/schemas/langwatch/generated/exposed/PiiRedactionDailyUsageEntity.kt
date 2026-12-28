package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * PII redaction model usage per UTC day, organization, use ("trace_masking", "evaluator") and
 * outcome, owned by data-privacy: batches, texts, characters, model calls and held repeats.
 * The free columns sum its unpriced calls: billable characters, and what they cost LangWatch.
 */
class PiiRedactionDailyUsageEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<PiiRedactionDailyUsageEntity>(PiiRedactionDailyUsageTable)

    val day by PiiRedactionDailyUsageTable.day
    val organizationId by PiiRedactionDailyUsageTable.organizationId
    val use by PiiRedactionDailyUsageTable.use
    val outcome by PiiRedactionDailyUsageTable.outcome
    var batches by PiiRedactionDailyUsageTable.batches
    var texts by PiiRedactionDailyUsageTable.texts
    var characters by PiiRedactionDailyUsageTable.characters
    var calls by PiiRedactionDailyUsageTable.calls
    var heldTexts by PiiRedactionDailyUsageTable.heldTexts
    var heldCalls by PiiRedactionDailyUsageTable.heldCalls
    var oversizedBatches by PiiRedactionDailyUsageTable.oversizedBatches
    var freeCharacters by PiiRedactionDailyUsageTable.freeCharacters
    var freeCostNanoUsd by PiiRedactionDailyUsageTable.freeCostNanoUsd
    var updatedAt by PiiRedactionDailyUsageTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(PiiRedactionDailyUsageTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
