#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// A Dashboard page (ENG-7467): a tab of a dashboard. Every dashboard has at least one. A page can be
/// limited to selected teams; with no limit it is open to everyone who can open its dashboard. Limits
/// bind Dashboard Viewers only and are enforced in SpiceDB (ADR-0060).
///
/// @property order - Sort key of the tab, ascending
/// @property teamLimited - Whether the page is limited to its `teamLimits` teams. Stays true when the
/// page is limited to no team, as when its last limited team is deleted: such a
/// page is open to no Dashboard Viewer, never reopened to all of them.
/// </summary>
public partial class DashboardPage
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Dashboard Dashboard { get; set; } = null!;

    public string DashboardId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public int Order { get; set; } = 0;

    public bool TeamLimited { get; set; } = false;

    public virtual ICollection<DashboardWidget> Widgets { get; set; } = new List<DashboardWidget>();

    public virtual ICollection<DashboardPageTeam> TeamLimits { get; set; } = new List<DashboardPageTeam>();
}
