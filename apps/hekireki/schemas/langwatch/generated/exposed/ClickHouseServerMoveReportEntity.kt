package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/**
 * What each serving process follows of a move, stamped by the database's clock. A process that
 * serves (the upgrade ledger's roster) with no report here does not follow moves.
 */
class ClickHouseServerMoveReportEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<ClickHouseServerMoveReportEntity>(ClickHouseServerMoveReportTable)

    val organizationId by ClickHouseServerMoveReportTable.organizationId

    /** The process id of the serving roster: `<host>:<pid>:<role>`. */
    val processId by ClickHouseServerMoveReportTable.processId
    var number by ClickHouseServerMoveReportTable.number

    /** Writes that started under an earlier number and still run. */
    var earlierWrites by ClickHouseServerMoveReportTable.earlierWrites
    var reportedAt by ClickHouseServerMoveReportTable.reportedAt
}
