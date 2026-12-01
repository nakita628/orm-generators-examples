package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Represents a team within an organization.
 * Enables group-based access control and collaboration.
 *
 * @property id - Unique identifier for the team
 * @property name - Display name of the team
 * @property organization - The parent organization
 * @property teamUsers - Users who are part of this team
 * @property workspaceTeams - Workspaces this team has access to
 */
class TeamEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, TeamEntity>(TeamTable)

    var createdAt by TeamTable.createdAt
    var updatedAt by TeamTable.updatedAt
    var name by TeamTable.name
    var organizationId by TeamTable.organizationId
    var organization by OrganizationEntity referencedOn TeamTable.organizationId
    val teamUsers by TeamUserEntity referrersOn TeamUserTable.teamId
    val workspaceTeams by WorkspaceTeamEntity referrersOn WorkspaceTeamTable.teamId

    /**
     * The dashboards this team's Dashboard Viewers are limited to (ENG-7469). None means every dashboard
     * of the team's workspaces. A limit only narrows the team's own workspace grant (D5).
     */
    val dashboardLimits by TeamDashboardEntity referrersOn TeamDashboardTable.teamId

    /**
     * Whether the team's Dashboard Viewers are limited to `dashboardLimits` (ENG-7469). Set only by the
     * limits write, never by a cascade: a team whose selected dashboards are all deleted stays limited and
     * reaches no dashboard, rather than silently widening to every dashboard (fail closed).
     */
    var dashboardLimited by TeamTable.dashboardLimited
    val pageLimits by DashboardPageTeamEntity referrersOn DashboardPageTeamTable.teamId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(TeamTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
