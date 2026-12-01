#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// Represents a dashboard containing multiple charts.
/// Dashboards aggregate analytics insights at the workspace level.
///
/// @property id - Unique identifier for the dashboard
/// @property name - Display name of the dashboard
/// @property workspace - The workspace this dashboard belongs to
/// @property widgets - Charts on this dashboard
/// @property filters - The dashboard filters pinned to its top bar, in order: `{ id, field, operator, label }`,
/// at most 10 (ADR-0026). Each viewer's picks live in their own browser, not here.
/// @property createdBy - User who created the dashboard
/// </summary>
public partial class Dashboard
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public virtual Workspace Workspace { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public virtual User? Creator { get; set; }

    public string? CreatedBy { get; set; }

    public virtual ICollection<DashboardWidget> Widgets { get; set; } = new List<DashboardWidget>();

    public string Filters { get; set; } = "[]";

    public virtual ICollection<DashboardPage> Pages { get; set; } = new List<DashboardPage>();

    public virtual ICollection<TeamDashboard> TeamLimits { get; set; } = new List<TeamDashboard>();
}
