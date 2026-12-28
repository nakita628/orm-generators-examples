#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// What one daily check of an online evaluation counted (ADR-283): never a trace id or text.
/// </summary>
public partial class EvaluationReviewCheck
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string MonitorId { get; set; } = null!;

    /// <summary>
    /// thumbs | rejudge
    /// </summary>
    public string Kind { get; set; } = null!;

    /// <summary>
    /// The UTC day it ran, YYYY-MM-DD
    /// </summary>
    public string Day { get; set; } = null!;

    /// <summary>
    /// The evaluator version it checked; null when the evaluation has none
    /// </summary>
    public int? EvaluatorVersion { get; set; }

    public int Compared { get; set; }

    public int Agreed { get; set; }

    /// <summary>
    /// Why judging again ended early: budget | errors | no_model | no_results
    /// </summary>
    public string? Note { get; set; }

    public DateTime CreatedAt { get; set; }
}
