#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// One dashboard a team's Dashboard Viewers are limited to. Only dashboards of the team's workspaces
/// count: a row whose dashboard's workspace no longer grants the team is ignored by SpiceDB (ADR-0060)
/// and removed when that grant is removed.
/// </summary>
public partial class TeamDashboard
{
    public DateTime CreatedAt { get; set; }

    public virtual Team Team { get; set; } = null!;

    public string TeamId { get; set; } = null!;

    public virtual Dashboard Dashboard { get; set; } = null!;

    public string DashboardId { get; set; } = null!;
}
