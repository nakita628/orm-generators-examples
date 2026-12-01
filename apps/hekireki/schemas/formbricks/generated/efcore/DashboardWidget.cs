#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// A Widget: one block on one Dashboard page — a chart's placement, or a layout block (image, text,
/// separator). Widgets are positioned on the page's 12-column grid.
///
/// @property kind - What the widget shows. Only `chart` widgets reference a chart.
/// @property chart - The chart a `chart` widget shows. A chart sits on a page at most once, but can sit
/// on several pages of one dashboard.
/// @property content - [DashboardWidgetContent] An image or text widget's own content; null otherwise
/// @property layout - Grid layout configuration (x, y, width, height)
/// @property order - Display order within the page
/// </summary>
public partial class DashboardWidget
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Dashboard Dashboard { get; set; } = null!;

    public string DashboardId { get; set; } = null!;

    public virtual DashboardPage Page { get; set; } = null!;

    public string PageId { get; set; } = null!;

    public DashboardWidgetKind Kind { get; set; } = DashboardWidgetKind.Chart;

    public virtual Chart? Chart { get; set; }

    public string? ChartId { get; set; }

    /// <summary>
    /// [DashboardWidgetContent]
    /// </summary>
    public string? Content { get; set; }

    /// <summary>
    /// [WidgetLayout] - Grid layout: { x, y, w, h }
    /// </summary>
    public string Layout { get; set; } = "{\"x\":0,\"y\":0,\"w\":4,\"h\":12}";

    public int Order { get; set; } = 0;
}
