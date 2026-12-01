#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// One team a Dashboard page is limited to.
/// </summary>
public partial class DashboardPageTeam
{
    public DateTime CreatedAt { get; set; }

    public virtual DashboardPage Page { get; set; } = null!;

    public string PageId { get; set; } = null!;

    public virtual Team Team { get; set; } = null!;

    public string TeamId { get; set; } = null!;
}
