#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// One staff access request and, once redeemed, the one-hour session it became.
/// </summary>
public partial class StaffAccessRequest
{
    public string Id { get; set; } = null!;

    public string RequesterId { get; set; } = null!;

    public string OwnerUserId { get; set; } = null!;

    public List<string>? Scopes { get; set; }

    /// <summary>
    /// The ops functions the approval named; the passkey signed this list.
    /// </summary>
    public List<string>? Functions { get; set; } = new List<string>();

    public string? OrganizationId { get; set; }

    public string? OrganizationName { get; set; }

    /// <summary>
    /// A copy side's other organization, signed with the approval (staff-access module ADR-002).
    /// </summary>
    public string? CounterpartOrganizationId { get; set; }

    public string? CounterpartOrganizationName { get; set; }

    /// <summary>
    /// What a copy target may create, fixed when asked; shown, signed and enforced as stored.
    /// </summary>
    public List<string>? CopyGrant { get; set; } = new List<string>();

    /// <summary>
    /// The people an `account:suspend` request names; the passkey signs them (ADR-209).
    /// </summary>
    public List<string>? SubjectUserIds { get; set; } = new List<string>();

    /// <summary>
    /// The domains a `signup:ban-domain` request names; the passkey signs them (ADR-218).
    /// </summary>
    public List<string>? BannedDomains { get; set; } = new List<string>();

    /// <summary>
    /// The domains a `signup:allow-plus-domain` request names; the passkey signs them (ADR-221).
    /// </summary>
    public List<string>? PlusAddressDomains { get; set; } = new List<string>();

    /// <summary>
    /// `allow` or `remove`, only on a `signup:allow-plus-domain` request; signed (ADR-221).
    /// </summary>
    public string? PlusAddressChange { get; set; }

    /// <summary>
    /// How long an `ops:lease` lasts from its redeem; the passkey signs it (ADR-219).
    /// </summary>
    public int? LeaseMinutes { get; set; }

    /// <summary>
    /// The flag a `platform:feature-flag-rule` request sets, the value, and the organizations it
    /// names; the passkey signs all three (ADR-222).
    /// </summary>
    public string? FeatureFlagKey { get; set; }

    public bool? FeatureFlagEnabled { get; set; }

    public List<string>? FeatureFlagOrganizationIds { get; set; } = new List<string>();

    public string Reason { get; set; } = null!;

    public string CodeChallenge { get; set; } = null!;

    public string Machine { get; set; } = null!;

    public string? RequestIp { get; set; }

    public string Status { get; set; } = null!;

    public DateTime ExpiresAt { get; set; }

    public DateTime? ApprovedAt { get; set; }

    public bool SpendApproved { get; set; } = false;

    public string? ApprovalCredentialId { get; set; }

    public string? ApprovalSignature { get; set; }

    public string? SignedHash { get; set; }

    public DateTime? RedeemedAt { get; set; }

    public string? PinnedIp { get; set; }

    public string? ApiKeyId { get; set; }

    public string? HashedOpsToken { get; set; }

    public string? OpsTokenLookupId { get; set; }

    public DateTime? AccessExpiresAt { get; set; }

    public DateTime? RevokedAt { get; set; }

    public string? RevokedByUserId { get; set; }

    public string? RevokeCause { get; set; }

    public DateTime? EndAuditedAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
