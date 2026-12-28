package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * What each serving process follows of a move, stamped by the database's clock. A process that
 * serves (the upgrade ledger's roster) with no report here does not follow moves.
 */
object ClickHouseServerMoveReportTable : CompositeIdTable("\"ClickHouseServerMoveReport\"") {
    val organizationId = text("organizationId").entityId()

    /** The process id of the serving roster: `<host>:<pid>:<role>`. */
    val processId = text("processId").entityId()
    val number = integer("number")

    /** Writes that started under an earlier number and still run. */
    val earlierWrites = integer("earlierWrites")
    val reportedAt = pgTimestamp("reportedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(organizationId, processId, name = "\"ClickHouseServerMoveReport_pkey\"")
}
