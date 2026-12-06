#nullable enable

using System;
using System.Collections.Generic;

namespace Rallly.Models;

public partial class ContactGroup
{
    public string Id { get; set; } = null!;

    public string SpaceId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Space Space { get; set; } = null!;

    public virtual ICollection<ContactGroupMember> Members { get; set; } = new List<ContactGroupMember>();
}
