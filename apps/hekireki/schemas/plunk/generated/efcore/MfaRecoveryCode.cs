#nullable enable

using System;

namespace Plunk.Models;

/// <summary>
/// Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
/// TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
/// and lets a submitted code be found with one indexed lookup.
/// </summary>
public partial class MfaRecoveryCode
{
    public string Id { get; set; } = null!;

    public virtual User User { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public string CodeHash { get; set; } = null!;

    public DateTime? UsedAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
