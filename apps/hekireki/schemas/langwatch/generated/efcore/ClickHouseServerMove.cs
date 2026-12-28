#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// An organization's move between ClickHouse servers, owned by process-stores: one row per
/// organization that ever moved. Which server serves it is `Organization.privateClickHouseLabel`.
/// Spec: specs/private-dataplane/clickhouse-live-switch.feature.
/// </summary>
public partial class ClickHouseServerMove
{
    public string OrganizationId { get; set; } = null!;

    /// <summary>
    /// The label of the staged route the organization moves to or back from.
    /// </summary>
    public string Label { get; set; } = null!;

    /// <summary>
    /// Grows with every change, so a process reports exactly the state it follows.
    /// </summary>
    public int Number { get; set; }

    /// <summary>
    /// open | held
    /// </summary>
    public string Phase { get; set; } = null!;

    /// <summary>
    /// When the hold began, and when any reader opens it again unless its driver renews it.
    /// </summary>
    public DateTime? HeldSince { get; set; }

    public DateTime? HeldUntil { get; set; }

    /// <summary>
    /// The database of aliases its writes go through; null while no move is prepared.
    /// </summary>
    public string? WriteDatabase { get; set; }

    /// <summary>
    /// On a managed server, which has no alias tables: the role its writes name instead.
    /// </summary>
    public string? WriteRole { get; set; }

    /// <summary>
    /// The role its writes name once a hold ran out, while the user's default role is closed.
    /// </summary>
    public string? ReturnRole { get; set; }

    /// <summary>
    /// out | back: the way `copiedSince` was copied, kept when a move is undone; null once switched.
    /// </summary>
    public string? Direction { get; set; }

    /// <summary>
    /// Why the state last changed, for the operator who reads it.
    /// </summary>
    public string? Note { get; set; }

    /// <summary>
    /// Every row written before this is on the other server; null until a full copy ended.
    /// </summary>
    public DateTime? CopiedSince { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
