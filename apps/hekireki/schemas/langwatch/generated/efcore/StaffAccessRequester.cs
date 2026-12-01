#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// An operator's enrolled coding agent (ADR-202, staff-access module). Its key `lwsr_&lt;lookupId&gt;_&lt;secret&gt;`
/// can only create, poll, redeem and end its own staff access requests; the secret is stored as its SHA-256 hash.
/// </summary>
public partial class StaffAccessRequester
{
    public string Id { get; set; } = null!;

    public string OwnerUserId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string LookupId { get; set; } = null!;

    public string HashedSecret { get; set; } = null!;

    public DateTime ExpiresAt { get; set; }

    public DateTime? RevokedAt { get; set; }

    public DateTime? LastUsedAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
