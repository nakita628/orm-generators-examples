#nullable enable

using System;
using System.Collections.Generic;

namespace Plunk.Models;

/// <summary>
/// A second factor a user signs in with. Kept off the User row because UserService caches whole
/// users in Redis, and secrets must not be copied there. One row per factor: at most one
/// authenticator app, and any number of passkeys.
/// </summary>
public partial class MfaFactor
{
    public string Id { get; set; } = null!;

    public virtual User User { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public MfaFactorType Type { get; set; }

    public string? Secret { get; set; }

    public int? LastUsedStep { get; set; }

    public string? CredentialId { get; set; }

    public byte[]? PublicKey { get; set; }

    public long? Counter { get; set; }

    public List<string>? Transports { get; set; }

    public string? Name { get; set; }

    public DateTime? VerifiedAt { get; set; }

    public DateTime? LastUsedAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
