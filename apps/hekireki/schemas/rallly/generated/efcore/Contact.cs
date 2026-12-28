#nullable enable

using System;
using System.Collections.Generic;

namespace Rallly.Models;

/// <summary>
/// A person outside the space that its members invite to polls. One row per
/// address per space: the address book belongs to the space, not to the
/// member who added the contact.
/// </summary>
public partial class Contact
{
    public string Id { get; set; } = null!;

    public string SpaceId { get; set; } = null!;

    public string Email { get; set; } = null!;

    public string Name { get; set; } = null!;

    /// <summary>
    /// How the contact came to exist (`manual`, `import`, `response`); typed by the feature, not a DB enum, so the vocabulary grows without migrations
    /// </summary>
    public string Source { get; set; } = null!;

    /// <summary>
    /// The member whose action created the contact. Attribution only, never a visibility scope; cleared when that member's account is deleted so the contact outlives them
    /// </summary>
    public string? CreatedById { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Space Space { get; set; } = null!;

    public virtual User? CreatedBy { get; set; }

    public virtual ICollection<ContactGroupMember> Groups { get; set; } = new List<ContactGroupMember>();
}
