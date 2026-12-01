#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// A seat change billing refused because the organization held two live subscriptions,
/// kept until the admin who tried is told once that billing works again.
/// </summary>
public partial class BlockedSeatChange
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string UserId { get; set; } = null!;

    /// <summary>
    /// What was tried: { kind: "role_change", memberName, role } or { kind: "seat_purchase", seats }.
    /// </summary>
    public string Attempt { get; set; } = null!;

    /// <summary>
    /// The seats the change needs beyond the plan's current ones.
    /// </summary>
    public int Seats { get; set; }

    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// When the admin was emailed; null while the change still waits.
    /// </summary>
    public DateTime? NotifiedAt { get; set; }
}
