package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/**
 * One dashboard a team's Dashboard Viewers are limited to. Only dashboards of the team's workspaces
 * count: a row whose dashboard's workspace no longer grants the team is ignored by SpiceDB (ADR-0060)
 * and removed when that grant is removed.
 */
class TeamDashboardEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<TeamDashboardEntity>(TeamDashboardTable)

    var createdAt by TeamDashboardTable.createdAt
    val team by TeamEntity referencedOn TeamDashboardTable.teamId
    val teamId by TeamDashboardTable.teamId
    val dashboard by DashboardEntity referencedOn TeamDashboardTable.dashboardId
    val dashboardId by TeamDashboardTable.dashboardId
}
