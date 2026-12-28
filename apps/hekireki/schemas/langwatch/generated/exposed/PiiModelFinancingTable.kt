package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An organization whose PII redaction model LangWatch pays for, owned by data-privacy: when one
 * of its admins accepted paying instead, whether staff keep it free whatever its admins change,
 * and the last month operators heard its cap was reached.
 */
object PiiModelFinancingTable : IdTable<String>("\"PiiModelFinancing\"") {
    override val id = text("organizationId").entityId()
    val endedAt = pgTimestamp("endedAt", 3).nullable()
    val endedByUserId = text("endedByUserId").nullable()
    val keptFree = bool("keptFree").default(false)
    val capNoticedMonth = pgDate("capNoticedMonth").nullable()

    /** Staff keep PII checks free up to this much a month at list price; null when not. */
    val checksFreeMonthlyNanoUsd = long("checksFreeMonthlyNanoUsd").nullable()

    /** The monthly maximum staff set on PII checks; null for the default. */
    val checksMaximumNanoUsd = long("checksMaximumNanoUsd").nullable()

    /** The last maximum notice sent for checks, kept as capNoticedMonth is. */
    val checksNoticedMonth = pgDate("checksNoticedMonth").nullable()

    /** The maximum that notice named, and whether the checks were paid for; another has its own. */
    val checksNoticedMaximumNanoUsd = long("checksNoticedMaximumNanoUsd").nullable()
    val checksNoticedCharged = bool("checksNoticedCharged").nullable()
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"PiiModelFinancing_pkey\"")
}
