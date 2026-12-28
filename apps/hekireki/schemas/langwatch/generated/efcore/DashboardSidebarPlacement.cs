#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One member's own placement of a board in a product sidebar, over its shared home (ADR-003).
/// </summary>
public partial class DashboardSidebarPlacement
{
    public string Id { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    /// <summary>
    /// The sidebar the placement is in: llm-ops or me (Coding agents).
    /// </summary>
    public string HomeProduct { get; set; } = null!;

    public string DashboardId { get; set; } = null!;

    /// <summary>
    /// "added" lists the board there for the member; "removed" leaves it out. The last write wins.
    /// </summary>
    public string Placement { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
