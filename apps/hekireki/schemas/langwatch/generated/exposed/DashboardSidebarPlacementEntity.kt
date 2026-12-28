package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One member's own placement of a board in a product sidebar, over its shared home (ADR-003). */
class DashboardSidebarPlacementEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DashboardSidebarPlacementEntity>(DashboardSidebarPlacementTable)

    var userId by DashboardSidebarPlacementTable.userId
    var organizationId by DashboardSidebarPlacementTable.organizationId

    /** The sidebar the placement is in: llm-ops or me (Coding agents). */
    var homeProduct by DashboardSidebarPlacementTable.homeProduct
    var dashboardId by DashboardSidebarPlacementTable.dashboardId

    /** "added" lists the board there for the member; "removed" leaves it out. The last write wins. */
    var placement by DashboardSidebarPlacementTable.placement
    var createdAt by DashboardSidebarPlacementTable.createdAt
    var updatedAt by DashboardSidebarPlacementTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DashboardSidebarPlacementTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
