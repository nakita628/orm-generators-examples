package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A Widget: one block on one Dashboard page — a chart's placement, or a layout block (image, text,
 * separator). Widgets are positioned on the page's 12-column grid.
 *
 * @property kind - What the widget shows. Only `chart` widgets reference a chart.
 * @property chart - The chart a `chart` widget shows. A chart sits on a page at most once, but can sit
 * on several pages of one dashboard.
 * @property content - [DashboardWidgetContent] An image or text widget's own content; null otherwise
 * @property layout - Grid layout configuration (x, y, width, height)
 * @property order - Display order within the page
 */
object DashboardWidgetTable : IdTable<String>("\"DashboardWidget\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val dashboardId =
        reference(
            "dashboardId",
            DashboardTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"DashboardWidget_dashboardId_fkey\"",
        )
    val pageId =
        reference(
            "pageId",
            DashboardPageTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"DashboardWidget_pageId_fkey\"",
        )
    val kind =
        pgEnum("kind", "\"DashboardWidgetKind\"", DashboardWidgetKind.entries, DashboardWidgetKind::dbName).default(
            DashboardWidgetKind.CHART,
        )
    val chartId =
        optReference(
            "chartId",
            ChartTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"DashboardWidget_chartId_fkey\"",
        )

    /** [DashboardWidgetContent] */
    val content = jsonb<String>("content", { it }, { it }).nullable()

    /** [WidgetLayout] - Grid layout: { x, y, w, h } */
    val layout = jsonb<String>("layout", { it }, { it }).default("{\"x\":0,\"y\":0,\"w\":4,\"h\":12}")
    val order = integer("order").default(0)
    override val primaryKey = PrimaryKey(id, name = "\"DashboardWidget_pkey\"")

    init {
        index("\"DashboardWidget_dashboardId_order_idx\"", false, dashboardId, order)
        index("\"DashboardWidget_chartId_idx\"", false, chartId)
        uniqueIndex("\"DashboardWidget_pageId_chartId_key\"", pageId, chartId)
    }
}
