#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// One member's own order of a product sidebar's Dashboards section in one organization.
/// </summary>
public partial class DashboardSidebarOrder
{
    public string Id { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    /// <summary>
    /// The product whose sidebar section this orders: llm-ops, me, gateway or governance.
    /// </summary>
    public string HomeProduct { get; set; } = null!;

    /// <summary>
    /// Board ids in the member's order; a board not named lists after them, by name.
    /// </summary>
    public List<string>? DashboardIds { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
