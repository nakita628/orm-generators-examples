#nullable enable

namespace LangWatch.Models;

/// <summary>
/// One reader's own state on one insight (seen, done, kept, postponed, acted), folded from the
/// same stream: a personal insight's owner, or each member reading a team insight.
/// </summary>
public partial class InsightReaderProjection
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string InsightId { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public double? SeenAt { get; set; }

    public double? ArchivedAt { get; set; }

    public double? KeptAt { get; set; }

    /// <summary>
    /// Out of the reader's Inbox until then; NULL when not postponed.
    /// </summary>
    public double? PostponedUntil { get; set; }

    /// <summary>
    /// When they postponed it; NULL when not postponed.
    /// </summary>
    public double? PostponedAt { get; set; }

    /// <summary>
    /// Their last press or comment on the card: when, action | comment, and the action a
    /// press named (NULL for a comment). NULL until they made one.
    /// </summary>
    public double? ActedAt { get; set; }

    public string? ActionKind { get; set; }

    public string? ActionId { get; set; }

    public double CreatedAt { get; set; }

    public double UpdatedAt { get; set; }

    public double OccurredAt { get; set; }

    public double AcceptedAt { get; set; }

    public string LastEventId { get; set; } = null!;

    public string ProjectionVersion { get; set; } = null!;
}
