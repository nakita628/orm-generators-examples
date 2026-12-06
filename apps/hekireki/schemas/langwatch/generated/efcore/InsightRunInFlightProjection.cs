#nullable enable

namespace LangWatch.Models;

/// <summary>
/// A daily insights schedule's last run that started, folded from its run events (modules/insight,
/// ADR-004): in flight until it settles, then the last run: its start and how it ended.
/// </summary>
public partial class InsightRunInFlightProjection
{
    /// <summary>
    /// The schedule id, which is also its aggregate id.
    /// </summary>
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    /// <summary>
    /// The last run that started, its Langy conversation and when. NULL until one started.
    /// </summary>
    public string? RunId { get; set; }

    public string? ConversationId { get; set; }

    public double? StartedAt { get; set; }

    /// <summary>
    /// The last run that settled, started or not, and how it ended. NULL until one did.
    /// </summary>
    public string? LastSettledRunId { get; set; }

    public double? LastRunAt { get; set; }

    /// <summary>
    /// filed | nothing | failed | skipped
    /// </summary>
    public string? LastRunOutcome { get; set; }

    public string? LastRunReason { get; set; }

    public int? LastRunFiled { get; set; }

    /// <summary>
    /// How many insights the run found still true and renewed.
    /// </summary>
    public int? LastRunRenewed { get; set; }

    public string? LastRunConversationId { get; set; }

    /// <summary>
    /// The newest run the row took, started or settled: its id, its slot and when it started
    /// (NULL on a run that did not carry it). An older run's event leaves the row. NULL until one.
    /// </summary>
    public string? NewestRunId { get; set; }

    public double? NewestRunSlot { get; set; }

    public double? NewestRunSince { get; set; }

    /// <summary>
    /// The last settled run's slot and when it started (NULL on a run that did not carry it). An
    /// outcome of a run older than it leaves the row. NULL until one settled.
    /// </summary>
    public double? LastSettledRunSlot { get; set; }

    public double? LastSettledRunSince { get; set; }

    /// <summary>
    /// When the last settled run's turn started. NULL on a run that never started.
    /// </summary>
    public double? LastSettledRunStartedAt { get; set; }

    /// <summary>
    /// The run a newer run's start took the place of before it settled, and when its turn
    /// started, so its own outcome still reads its start. NULL until a start took one's place.
    /// </summary>
    public string? OvertakenRunId { get; set; }

    public double? OvertakenRunStartedAt { get; set; }

    public double CreatedAt { get; set; }

    public double UpdatedAt { get; set; }

    public double OccurredAt { get; set; }

    public double AcceptedAt { get; set; }

    public string LastEventId { get; set; } = null!;

    public string ProjectionVersion { get; set; } = null!;
}
