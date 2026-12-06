#nullable enable

using System;

namespace Rallly.Models;

public partial class ContactGroupMember
{
    public string GroupId { get; set; } = null!;

    public string ContactId { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual ContactGroup Group { get; set; } = null!;

    public virtual Contact Contact { get; set; } = null!;
}
