#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// One value of one Member attribute for one membership. A member holds several values for a key as
/// several rows ("Sweden", "Norway"). Deleted with the membership or the key.
///
/// @property value - Stored as entered (trimmed). Matching ignores case and surrounding spaces.
/// @property normalizedValue - `lower(trim(value))`, unique per member and key, so "sweden" next to
/// "Sweden" is one value
/// </summary>
public partial class MemberAttributeValue
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual MemberAttributeKey AttributeKey { get; set; } = null!;

    public string AttributeKeyId { get; set; } = null!;

    public virtual Membership Membership { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string Value { get; set; } = null!;

    public string NormalizedValue { get; set; } = null!;
}
