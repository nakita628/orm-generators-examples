package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One member's own order of a product sidebar's Dashboards section in one organization. */
object DashboardSidebarOrderTable : IdTable<String>("\"DashboardSidebarOrder\"") {
    override val id = text("id").clientDefault { nanoid(21) }.entityId()
    val userId = text("userId")
    val organizationId = text("organizationId")

    /** The product whose sidebar section this orders: llm-ops, me, gateway or governance. */
    val homeProduct = text("homeProduct")

    /** Board ids in the member's order; a board not named lists after them, by name. */
    val dashboardIds = array("dashboardIds", TextColumnType()).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"DashboardSidebarOrder_pkey\"")

    init {
        uniqueIndex("\"DashboardSidebarOrder_userId_organizationId_homeProduct_key\"", userId, organizationId, homeProduct)
    }
}
