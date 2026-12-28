#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One batch of an online evaluation's results that people reviewed, and what each of them said
/// (ADR-283). It holds ids and the answers given, never trace text.
/// </summary>
public partial class EvaluationReviewBatch
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string MonitorId { get; set; } = null!;

    /// <summary>
    /// The evaluator version every result in the batch was judged with; null when it has none
    /// </summary>
    public int? EvaluatorVersion { get; set; }

    /// <summary>
    /// [{ evaluationId, traceId, passed, score, label }]
    /// </summary>
    public string Items { get; set; } = null!;

    /// <summary>
    /// By evaluation id: { outcome, userId, annotationId, at }
    /// </summary>
    public string Reviews { get; set; } = "{}";

    public string CreatedById { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime? ClosedAt { get; set; }

    /// <summary>
    /// The monitor's id while the batch is open and null after, so only one is open at a time
    /// </summary>
    public string? OpenMonitorId { get; set; }
}
