#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// An admin asked for overseer access to the organization's personal projects (modules/organization/
/// specs/overseer-access-request.feature). One row per organization; it never turns access on.
/// </summary>
public partial class OverseerAccessRequest
{
    public string OrganizationId { get; set; } = null!;

    public string RequestedByUserId { get; set; } = null!;

    public string? Reason { get; set; }

    public DateTime RequestedAt { get; set; }

    /// <summary>
    /// When LangWatch staff were told; null while they were not.
    /// </summary>
    public DateTime? StaffNotifiedAt { get; set; }
}
