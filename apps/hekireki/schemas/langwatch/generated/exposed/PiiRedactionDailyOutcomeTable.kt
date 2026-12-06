package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Strict batches routed to the PII redaction model, per UTC day, organization and outcome, owned
 * by data-privacy: "ok" or "held" when the model answered, else the reason it fell back to Presidio.
 */
object PiiRedactionDailyOutcomeTable : CompositeIdTable("\"PiiRedactionDailyOutcome\"") {
    val day = pgDate("day").entityId()
    val organizationId = text("organizationId").entityId()
    val outcome = text("outcome").entityId()
    val batches = integer("batches").default(0)
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(day, organizationId, outcome, name = "\"PiiRedactionDailyOutcome_pkey\"")
}
