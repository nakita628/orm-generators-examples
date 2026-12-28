#nullable enable

using System;
using System.Collections.Generic;

namespace Plunk.Models;

/// <summary>
/// A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
/// never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
/// </summary>
public partial class ApiKey
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public virtual Project Project { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string Hash { get; set; } = null!;

    public string LastFour { get; set; } = null!;

    public ApiKeyFormat Format { get; set; }

    /// <summary>
    /// fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
    /// resource -&gt; "read" | "write"; a missing resource means no access.
    /// </summary>
    public bool FullAccess { get; set; } = true;

    public string Permissions { get; set; } = "{}";

    /// <summary>
    /// A separate flag so deleting the last allowed domain blocks the key instead of opening it up
    /// </summary>
    public bool DomainRestricted { get; set; } = false;

    public virtual ICollection<ApiKeyDomain> Domains { get; set; } = new List<ApiKeyDomain>();

    public DateTime? ExpiresAt { get; set; }

    public DateTime? ExpiryWarnedAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public string? CreatedById { get; set; }

    public virtual User? CreatedBy { get; set; }

    public string? CreatedByEmail { get; set; }

    public DateTime? LastUsedAt { get; set; }

    public DateTime? RevokedAt { get; set; }

    public string? RevokedById { get; set; }

    public virtual User? RevokedBy { get; set; }

    public string? RevokedByEmail { get; set; }

    public string? RevokeReason { get; set; }

    /// <summary>
    /// Set on the old key when it is rolled
    /// </summary>
    public string? ReplacedById { get; set; }

    public virtual ApiKey? ReplacedBy { get; set; }

    public virtual ApiKey? Replaces { get; set; }

    public DateTime UpdatedAt { get; set; }
}
