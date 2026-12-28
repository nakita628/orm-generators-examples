#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// The online evaluation a project's topics are read from (at most one per project), and the move
/// from the daily topic clustering that created it: where its backfill got to and when it finished.
/// </summary>
public partial class TopicDefaultEvaluation
{
    public string ProjectId { get; set; } = null!;

    public string EvaluatorId { get; set; } = null!;

    /// <summary>
    /// The move's derived online evaluation id, written with the row; null once the move finished without one.
    /// </summary>
    public string? MonitorId { get; set; }

    /// <summary>
    /// Whether the move created its online evaluation; it creates it only while this is false.
    /// </summary>
    public bool MonitorCreated { get; set; } = false;

    /// <summary>
    /// The backfill's window and last sent trace, `&lt;since&gt;..&lt;before&gt;|&lt;ts&gt;:&lt;traceId&gt;`; saved as
    /// `&lt;since&gt;..&lt;before&gt;|` when the evaluation is marked created, before the first page.
    /// </summary>
    public string? BackfillAfter { get; set; }

    public DateTime? MovedAt { get; set; }

    /// <summary>
    /// Bumped by every write; a write lands only on the version its pass last read (ADR-266).
    /// </summary>
    public int Version { get; set; } = 0;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
