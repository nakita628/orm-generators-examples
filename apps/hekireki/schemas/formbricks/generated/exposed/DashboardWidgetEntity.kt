package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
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
class DashboardWidgetEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DashboardWidgetEntity>(DashboardWidgetTable)

    var createdAt by DashboardWidgetTable.createdAt
    var updatedAt by DashboardWidgetTable.updatedAt
    var dashboard by DashboardEntity referencedOn DashboardWidgetTable.dashboardId
    var dashboardId by DashboardWidgetTable.dashboardId
    var page by DashboardPageEntity referencedOn DashboardWidgetTable.pageId
    var pageId by DashboardWidgetTable.pageId
    var kind by DashboardWidgetTable.kind
    var chart by ChartEntity optionalReferencedOn DashboardWidgetTable.chartId
    var chartId by DashboardWidgetTable.chartId

    /** [DashboardWidgetContent] */
    var content by DashboardWidgetTable.content

    /** [WidgetLayout] - Grid layout: { x, y, w, h } */
    var layout by DashboardWidgetTable.layout
    var order by DashboardWidgetTable.order

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DashboardWidgetTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
