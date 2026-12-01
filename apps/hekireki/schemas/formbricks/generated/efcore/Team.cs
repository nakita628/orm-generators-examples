#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// Represents a team within an organization.
/// Enables group-based access control and collaboration.
///
/// @property id - Unique identifier for the team
/// @property name - Display name of the team
/// @property organization - The parent organization
/// @property teamUsers - Users who are part of this team
/// @property workspaceTeams - Workspaces this team has access to
/// </summary>
public partial class Team
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public virtual ICollection<TeamUser> TeamUsers { get; set; } = new List<TeamUser>();

    public virtual ICollection<WorkspaceTeam> WorkspaceTeams { get; set; } = new List<WorkspaceTeam>();

    /// <summary>
    /// The dashboards this team's Dashboard Viewers are limited to (ENG-7469). None means every dashboard
    /// of the team's workspaces. A limit only narrows the team's own workspace grant (D5).
    /// </summary>
    public virtual ICollection<TeamDashboard> DashboardLimits { get; set; } = new List<TeamDashboard>();

    /// <summary>
    /// Whether the team's Dashboard Viewers are limited to `dashboardLimits` (ENG-7469). Set only by the
    /// limits write, never by a cascade: a team whose selected dashboards are all deleted stays limited and
    /// reaches no dashboard, rather than silently widening to every dashboard (fail closed).
    /// </summary>
    public bool DashboardLimited { get; set; } = false;

    public virtual ICollection<DashboardPageTeam> PageLimits { get; set; } = new List<DashboardPageTeam>();
}
