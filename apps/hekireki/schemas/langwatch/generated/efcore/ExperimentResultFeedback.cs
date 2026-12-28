#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One person's verdict on one stored output of an experiment. Plain ids, no relations.
/// </summary>
public partial class ExperimentResultFeedback
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string ExperimentId { get; set; } = null!;

    /// <summary>
    /// "v1:" + sha256 of the output judged; see experiment-result-feedback-key.rules.ts
    /// </summary>
    public string ResultKey { get; set; } = null!;

    /// <summary>
    /// The run it was last given in; information only, not part of the identity.
    /// </summary>
    public string RunId { get; set; } = null!;

    /// <summary>
    /// The run's row, not the board's.
    /// </summary>
    public int RowIndex { get; set; }

    public string TargetId { get; set; } = null!;

    public string? TraceId { get; set; }

    /// <summary>
    /// Null once the author is erased.
    /// </summary>
    public string? UserId { get; set; }

    /// <summary>
    /// "up" or "down", checked by Zod at the boundary.
    /// </summary>
    public string Verdict { get; set; } = null!;

    public string? Comment { get; set; }

    /// <summary>
    /// A short free-text label the author put on the output; checked for length by Zod.
    /// </summary>
    public string? Category { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
