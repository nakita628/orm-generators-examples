#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One backfill of an online evaluation over the traces a project already stores: where it stands,
/// what it counted and spent, and how it ended (ADR-277).
/// </summary>
public partial class OnlineEvaluationBackfill
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string MonitorId { get; set; } = null!;

    /// <summary>
    /// The evaluation while the backfill runs, null once it ended: one runs per evaluation at a time
    /// </summary>
    public string? RunningMonitorId { get; set; }

    /// <summary>
    /// The evaluator version that judges, null for an evaluation with no saved evaluator
    /// </summary>
    public int? EvaluatorVersion { get; set; }

    /// <summary>
    /// The evaluation's updatedAt when the backfill started; an edit since stops it
    /// </summary>
    public DateTime MonitorRevision { get; set; }

    public DateTime FromAt { get; set; }

    public DateTime ToAt { get; set; }

    /// <summary>
    /// running, done or stopped
    /// </summary>
    public string Status { get; set; } = null!;

    /// <summary>
    /// user, amount, budget, changed, errors, limit, not_enabled, off, removed or stalled
    /// </summary>
    public string? StopReason { get; set; }

    /// <summary>
    /// The budget that stopped it by name, or the last error after 50 in a row
    /// </summary>
    public string? StopDetail { get; set; }

    /// <summary>
    /// The last trace read, newest first; null before the first page
    /// </summary>
    public DateTime? CursorAt { get; set; }

    public string? CursorTraceId { get; set; }

    /// <summary>
    /// Every page was read; it ends once the sent traces settled
    /// </summary>
    public bool ReadAll { get; set; } = false;

    /// <summary>
    /// How many traces the preview said it would judge
    /// </summary>
    public int Expected { get; set; } = 0;

    public int Checked { get; set; } = 0;

    public int Matched { get; set; } = 0;

    public int AlreadyJudged { get; set; } = 0;

    public int Sent { get; set; } = 0;

    public int Judged { get; set; } = 0;

    public int Skipped { get; set; } = 0;

    public int Failed { get; set; } = 0;

    public int ErrorStreak { get; set; } = 0;

    public double SpentUsd { get; set; } = 0.0;

    /// <summary>
    /// The most it spends; null only for an evaluation that pays no judge
    /// </summary>
    public double? LimitUsd { get; set; }

    public string? CreatedById { get; set; }

    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// When a page was read or a trace settled last
    /// </summary>
    public DateTime ProgressedAt { get; set; }

    public DateTime? FinishedAt { get; set; }
}
