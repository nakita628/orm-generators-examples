#nullable enable

namespace LangWatch.Models;

/// <summary>
/// Rebuildable operational message fact. One source event produces one row.
/// </summary>
public partial class LangyMessageProjection
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string ConversationId { get; set; } = null!;

    public string MessageId { get; set; } = null!;

    public string Role { get; set; } = null!;

    public string Parts { get; set; } = null!;

    /// <summary>
    /// Who sent the message; null for an answer, an import, or a row from before it was kept.
    /// </summary>
    public string? UserId { get; set; }

    public string SourceEventId { get; set; } = null!;

    public double OccurredAt { get; set; }

    public double AcceptedAt { get; set; }

    public double CreatedAt { get; set; }

    public double UpdatedAt { get; set; }
}
