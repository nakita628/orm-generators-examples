#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One result of an online evaluation judged again by a stronger model (ADR-283). It is never a row
/// of evaluation_runs, so nothing a customer reads as a result changes. Erased with its trace.
/// </summary>
public partial class EvaluationAuditResult
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string MonitorId { get; set; } = null!;

    /// <summary>
    /// The stored result that was judged again
    /// </summary>
    public string EvaluationId { get; set; } = null!;

    public string TraceId { get; set; } = null!;

    public int? EvaluatorVersion { get; set; }

    public string Model { get; set; } = null!;

    /// <summary>
    /// The UTC day it was judged again, YYYY-MM-DD
    /// </summary>
    public string Day { get; set; } = null!;

    /// <summary>
    /// agrees | differs | not_compared
    /// </summary>
    public string Agreement { get; set; } = null!;

    public bool? Passed { get; set; }

    public string? Label { get; set; }

    public string? Error { get; set; }

    public double? CostUsd { get; set; }

    public DateTime CreatedAt { get; set; }
}
