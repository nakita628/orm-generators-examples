package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Strict batches routed to the PII redaction model, per UTC day, organization and outcome, owned
 * by data-privacy: "ok" or "held" when the model answered, else the reason it fell back to Presidio.
 */
class PiiRedactionDailyOutcomeEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<PiiRedactionDailyOutcomeEntity>(PiiRedactionDailyOutcomeTable)

    val day by PiiRedactionDailyOutcomeTable.day
    val organizationId by PiiRedactionDailyOutcomeTable.organizationId
    val outcome by PiiRedactionDailyOutcomeTable.outcome
    var batches by PiiRedactionDailyOutcomeTable.batches
    var updatedAt by PiiRedactionDailyOutcomeTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(PiiRedactionDailyOutcomeTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
