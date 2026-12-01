#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// Member attribute values an invite carries. Copied onto the membership when the person accepts.
/// </summary>
public partial class InviteAttributeValue
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual Invite Invite { get; set; } = null!;

    public string InviteId { get; set; } = null!;

    public virtual MemberAttributeKey AttributeKey { get; set; } = null!;

    public string AttributeKeyId { get; set; } = null!;

    public string Value { get; set; } = null!;

    public string NormalizedValue { get; set; } = null!;
}
