#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// Durable delivery metadata, owned by the dataset. Failure never pauses classification.
/// </summary>
public partial class TaxonomyContextDelivery
{
    public string FeedbackDirectoryId { get; set; } = null!;

    public virtual FeedbackDirectory FeedbackDirectory { get; set; } = null!;

    public int DesiredVersion { get; set; } = 1;

    public string DesiredGraphId { get; set; } = null!;

    public int DesiredGraphRevision { get; set; }

    public int AppliedVersion { get; set; } = 0;

    public string? AppliedGraphId { get; set; }

    public int? AppliedGraphRevision { get; set; }

    public string? AppliedContentHash { get; set; }

    public int Attempts { get; set; } = 0;

    public DateTime NextAttemptAt { get; set; }

    public string? LeaseToken { get; set; }

    public DateTime? LeaseExpiresAt { get; set; }

    public string CorrelationId { get; set; } = null!;

    public string? LastFailureCategory { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
