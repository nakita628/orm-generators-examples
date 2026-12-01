package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One member's own order of a product sidebar's Dashboards section in one organization. */
class DashboardSidebarOrderEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DashboardSidebarOrderEntity>(DashboardSidebarOrderTable)

    var userId by DashboardSidebarOrderTable.userId
    var organizationId by DashboardSidebarOrderTable.organizationId

    /** The product whose sidebar section this orders: llm-ops, me, gateway or governance. */
    var homeProduct by DashboardSidebarOrderTable.homeProduct

    /** Board ids in the member's order; a board not named lists after them, by name. */
    var dashboardIds by DashboardSidebarOrderTable.dashboardIds
    var createdAt by DashboardSidebarOrderTable.createdAt
    var updatedAt by DashboardSidebarOrderTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DashboardSidebarOrderTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
