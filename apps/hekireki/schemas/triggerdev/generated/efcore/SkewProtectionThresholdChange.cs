#nullable enable

using System;

namespace Trigger.Models;

/// <summary>
/// One row per change to a skew protection threshold (the environment's, or one task's): set,
/// moved or cleared. Written in the same transaction as the change. Read by the Deployments
/// History popover.
/// </summary>
public partial class SkewProtectionThresholdChange
{
    public string Id { get; set; } = null!;

    public virtual RuntimeEnvironment Environment { get; set; } = null!;

    public string EnvironmentId { get; set; } = null!;

    /// <summary>
    /// The task whose threshold changed. Null for the environment's threshold.
    /// </summary>
    public string? TaskIdentifier { get; set; }

    /// <summary>
    /// "set" | "cleared" | "cleared-by-rollback"
    /// </summary>
    public string Kind { get; set; } = null!;

    /// <summary>
    /// The threshold version the row is about (for a clear, the version that was cleared).
    /// </summary>
    public string Version { get; set; } = null!;

    /// <summary>
    /// The current deployment's version when the change was made.
    /// </summary>
    public string? CurrentVersion { get; set; }

    /// <summary>
    /// "dashboard" | "api" | "rollback" | "migrated"
    /// </summary>
    public string Source { get; set; } = null!;

    public string? UserId { get; set; }

    public string? ApiKeyName { get; set; }

    public DateTime CreatedAt { get; set; }
}
