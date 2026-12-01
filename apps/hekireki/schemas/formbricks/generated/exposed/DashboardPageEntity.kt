package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A Dashboard page (ENG-7467): a tab of a dashboard. Every dashboard has at least one. A page can be
 * limited to selected teams; with no limit it is open to everyone who can open its dashboard. Limits
 * bind Dashboard Viewers only and are enforced in SpiceDB (ADR-0060).
 *
 * @property order - Sort key of the tab, ascending
 * @property teamLimited - Whether the page is limited to its `teamLimits` teams. Stays true when the
 * page is limited to no team, as when its last limited team is deleted: such a
 * page is open to no Dashboard Viewer, never reopened to all of them.
 */
class DashboardPageEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DashboardPageEntity>(DashboardPageTable)

    var createdAt by DashboardPageTable.createdAt
    var updatedAt by DashboardPageTable.updatedAt
    var dashboard by DashboardEntity referencedOn DashboardPageTable.dashboardId
    var dashboardId by DashboardPageTable.dashboardId
    var name by DashboardPageTable.name
    var order by DashboardPageTable.order
    var teamLimited by DashboardPageTable.teamLimited
    val widgets by DashboardWidgetEntity referrersOn DashboardWidgetTable.pageId
    val teamLimits by DashboardPageTeamEntity referrersOn DashboardPageTeamTable.pageId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DashboardPageTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
