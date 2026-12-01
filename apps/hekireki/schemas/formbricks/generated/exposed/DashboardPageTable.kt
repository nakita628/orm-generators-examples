package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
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
object DashboardPageTable : IdTable<String>("\"DashboardPage\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val dashboardId =
        reference(
            "dashboardId",
            DashboardTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"DashboardPage_dashboardId_fkey\"",
        )
    val name = text("name")
    val order = integer("order").default(0)
    val teamLimited = bool("teamLimited").default(false)
    override val primaryKey = PrimaryKey(id, name = "\"DashboardPage_pkey\"")

    init {
        index("\"DashboardPage_dashboardId_order_idx\"", false, dashboardId, order)
    }
}
