#nullable enable

using System;

namespace Teable.Models;

/// <summary>
/// Durable ownership evidence for one in-flight v1 provisioning attempt.
/// A stale row is the only proof the reconciler accepts that the writer which
/// left a resource `pending` is gone; a `pending` resource without one has an
/// unknown owner and is never converged automatically.
/// </summary>
public partial class ProvisionAttempt
{
    public string ResourceType { get; set; } = null!;

    public string ResourceId { get; set; } = null!;

    public string? BaseId { get; set; }

    public string AttemptId { get; set; } = null!;

    public string Owner { get; set; } = null!;

    public DateTime StartedTime { get; set; }

    public DateTime HeartbeatTime { get; set; }
}
