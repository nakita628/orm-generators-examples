package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One dashboard a team's Dashboard Viewers are limited to. Only dashboards of the team's workspaces
 * count: a row whose dashboard's workspace no longer grants the team is ignored by SpiceDB (ADR-0060)
 * and removed when that grant is removed.
 */
object TeamDashboardTable : CompositeIdTable("\"TeamDashboard\"") {
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val teamId =
        reference(
            "teamId",
            TeamTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"TeamDashboard_teamId_fkey\"",
        )
    val dashboardId =
        reference(
            "dashboardId",
            DashboardTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"TeamDashboard_dashboardId_fkey\"",
        )
    override val primaryKey = PrimaryKey(teamId, dashboardId, name = "\"TeamDashboard_pkey\"")

    init {
        addIdColumn(teamId)
        addIdColumn(dashboardId)
        index("\"TeamDashboard_dashboardId_idx\"", false, dashboardId)
    }
}
