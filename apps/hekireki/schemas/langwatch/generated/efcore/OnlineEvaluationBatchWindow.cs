#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// One window of a batch-level online evaluation: what it matched and sent, and how it ended
/// (ADR-261). The window's end identifies it; a row is claimed before the window runs.
/// </summary>
public partial class OnlineEvaluationBatchWindow
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string MonitorId { get; set; } = null!;

    public DateTime PeriodStart { get; set; }

    public DateTime PeriodEnd { get; set; }

    /// <summary>
    /// running, judged, capped, limited, failed or crashed
    /// </summary>
    public string Status { get; set; } = null!;

    public int Matched { get; set; } = 0;

    public int Sent { get; set; } = 0;

    public string? Error { get; set; }

    public DateTime StartedAt { get; set; }

    public DateTime? FinishedAt { get; set; }

    /// <summary>
    /// When the batch clock recorded that the window's results settled (ADR-263)
    /// </summary>
    public DateTime? ReportedAt { get; set; }

    /// <summary>
    /// Its late traces are judged up to this time (ADR-261); null on an older release's window
    /// </summary>
    public DateTime? LateReadAt { get; set; }

    /// <summary>
    /// The late traces, or their conversations, that matched and sent already count (ADR-261)
    /// </summary>
    public List<string>? LateItems { get; set; } = new List<string>();

    /// <summary>
    /// The last trace a full read of its late traces reached, and when the read began (ADR-261)
    /// </summary>
    public string? LateAfterTraceId { get; set; }

    public DateTime? LateSinceAt { get; set; }

    /// <summary>
    /// Whether its items are conversations; null on an older release's window: traces
    /// </summary>
    public bool? ByConversation { get; set; }
}
