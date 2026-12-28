package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One member's own placement of a board in a product sidebar, over its shared home (ADR-003). */
object DashboardSidebarPlacementTable : IdTable<String>("\"DashboardSidebarPlacement\"") {
    override val id = text("id").clientDefault { nanoid(21) }.entityId()
    val userId = text("userId")
    val organizationId = text("organizationId")

    /** The sidebar the placement is in: llm-ops or me (Coding agents). */
    val homeProduct = text("homeProduct")
    val dashboardId = text("dashboardId")

    /** "added" lists the board there for the member; "removed" leaves it out. The last write wins. */
    val placement = text("placement")
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"DashboardSidebarPlacement_pkey\"")

    init {
        uniqueIndex("\"DashboardSidebarPlacement_member_board_key\"", userId, organizationId, homeProduct, dashboardId)
    }
}
