#nullable enable

using System;

namespace Langfuse.Models;

public partial class GroupMembership
{
    public string Id { get; set; } = null!;

    public string GroupId { get; set; } = null!;

    public virtual Group Group { get; set; } = null!;

    public string OrgMembershipId { get; set; } = null!;

    public virtual OrganizationMembership OrganizationMembership { get; set; } = null!;

    public DateTime CreatedAt { get; set; }
}
