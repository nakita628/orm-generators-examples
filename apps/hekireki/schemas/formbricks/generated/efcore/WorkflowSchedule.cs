#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// One row per enabled workflow with a Schedule trigger (ADR 0083), written in the transaction that
/// enables, disables or archives it. Kept off the `Workflow` row so a firing never moves its `updatedAt`,
/// which the editor uses to detect conflicting edits. The tick reads the rows whose `nextRunAt` has passed.
/// </summary>
public partial class WorkflowSchedule
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Workflow Workflow { get; set; } = null!;

    public string WorkflowId { get; set; } = null!;

    public virtual Workspace Workspace { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    /// <summary>
    /// The next scheduled time; moved on by the tick, only from the value it read.
    /// </summary>
    public DateTime NextRunAt { get; set; }

    /// <summary>
    /// The last run this schedule started; a firing while it is queued or running is skipped.
    /// </summary>
    public virtual WorkflowRun? LastRun { get; set; }

    public string? LastRunId { get; set; }
}
