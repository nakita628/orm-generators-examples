package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An organization whose PII redaction model LangWatch pays for, owned by data-privacy: when one
 * of its admins accepted paying instead, whether staff keep it free whatever its admins change,
 * and the last month operators heard its cap was reached.
 */
class PiiModelFinancingEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, PiiModelFinancingEntity>(PiiModelFinancingTable)

    var endedAt by PiiModelFinancingTable.endedAt
    var endedByUserId by PiiModelFinancingTable.endedByUserId
    var keptFree by PiiModelFinancingTable.keptFree
    var capNoticedMonth by PiiModelFinancingTable.capNoticedMonth

    /** Staff keep PII checks free up to this much a month at list price; null when not. */
    var checksFreeMonthlyNanoUsd by PiiModelFinancingTable.checksFreeMonthlyNanoUsd

    /** The monthly maximum staff set on PII checks; null for the default. */
    var checksMaximumNanoUsd by PiiModelFinancingTable.checksMaximumNanoUsd

    /** The last maximum notice sent for checks, kept as capNoticedMonth is. */
    var checksNoticedMonth by PiiModelFinancingTable.checksNoticedMonth

    /** The maximum that notice named, and whether the checks were paid for; another has its own. */
    var checksNoticedMaximumNanoUsd by PiiModelFinancingTable.checksNoticedMaximumNanoUsd
    var checksNoticedCharged by PiiModelFinancingTable.checksNoticedCharged
    var updatedAt by PiiModelFinancingTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(PiiModelFinancingTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
