package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One team a Dashboard page is limited to. */
object DashboardPageTeamTable : CompositeIdTable("\"DashboardPageTeam\"") {
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val pageId =
        reference(
            "pageId",
            DashboardPageTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"DashboardPageTeam_pageId_fkey\"",
        )
    val teamId =
        reference(
            "teamId",
            TeamTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"DashboardPageTeam_teamId_fkey\"",
        )
    override val primaryKey = PrimaryKey(pageId, teamId, name = "\"DashboardPageTeam_pkey\"")

    init {
        addIdColumn(pageId)
        addIdColumn(teamId)
        index("\"DashboardPageTeam_teamId_idx\"", false, teamId)
    }
}
