#nullable enable

using System;

namespace Trigger.Models;

/// <summary>
/// Run-queue partition of each environment placed away from today's node (partition 0).
/// No row means partition 0, and so does a RETIRED row: routing ignores its `partition`.
/// A row is created by a unique insert and changed only by
/// compare-and-set on `epoch`.
/// No foreign keys: the row is written before its RuntimeEnvironment row exists, so the
/// environment is placed before its API key can reach any process. A row turns STABLE
/// only after its RuntimeEnvironment row exists. The re-apply job completes or rolls back
/// rows left in PLACING, including ones whose environment was never created.
/// </summary>
public partial class RunQueuePlacement
{
    public string EnvironmentId { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public int Partition { get; set; }

    public int Epoch { get; set; } = 1;

    public RunQueuePlacementState State { get; set; }

    public RunQueuePlacementReason Reason { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
