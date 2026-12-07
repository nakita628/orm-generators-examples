#nullable enable

using System;

namespace Trigger.Models;

/// <summary>
/// Records of previously-valid API keys that are still accepted for authentication
/// during a grace window after rotation. Extend or end the grace period by updating `expiresAt`.
/// </summary>
public partial class RevokedApiKey
{
    public string Id { get; set; } = null!;

    public string ApiKey { get; set; } = null!;

    public virtual RuntimeEnvironment RuntimeEnvironment { get; set; } = null!;

    public string RuntimeEnvironmentId { get; set; } = null!;

    public DateTime ExpiresAt { get; set; }

    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// Set when the rotated key is known to be compromised. Until `expiresAt` it can only
    /// trigger tasks, instead of keeping full access for the grace period.
    /// </summary>
    public DateTime? QuarantinedAt { get; set; }

    /// <summary>
    /// When a quarantined key was last used, so its owner can tell whether anything still uses it.
    /// Written at most once a minute, and only while the key is quarantined.
    /// </summary>
    public DateTime? LastUsedAt { get; set; }
}
