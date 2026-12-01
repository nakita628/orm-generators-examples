package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/** One team a Dashboard page is limited to. */
class DashboardPageTeamEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<DashboardPageTeamEntity>(DashboardPageTeamTable)

    var createdAt by DashboardPageTeamTable.createdAt
    val page by DashboardPageEntity referencedOn DashboardPageTeamTable.pageId
    val pageId by DashboardPageTeamTable.pageId
    val team by TeamEntity referencedOn DashboardPageTeamTable.teamId
    val teamId by DashboardPageTeamTable.teamId
}
