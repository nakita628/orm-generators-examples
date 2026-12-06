#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// An organization-level home for contacts, their attribute keys and segments. Workspaces link to one
/// directory (or none); several workspaces can share one.
///
/// @property name - Required, unique per organization. The 6.3 migration names each directory after its
/// workspace.
/// @property matchingKey - How a contact is matched: email or userId. Chosen at creation, never changed.
/// @property isArchived - An archived directory has no workspaces and keeps its contacts out of view. Only
/// an explicit archive sets it; an active directory may have no workspaces (ADR 0064).
/// @property workspaces - Workspaces that use this directory. Removing or deleting the last one leaves the
/// directory active.
/// </summary>
public partial class ContactDirectory
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public ContactDirectoryMatchingKey MatchingKey { get; set; }

    public bool IsArchived { get; set; } = false;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public virtual ICollection<Workspace> Workspaces { get; set; } = new List<Workspace>();

    public virtual ICollection<Contact> Contacts { get; set; } = new List<Contact>();

    public virtual ICollection<ContactAttributeKey> AttributeKeys { get; set; } = new List<ContactAttributeKey>();

    public virtual ICollection<Segment> Segments { get; set; } = new List<Segment>();
}
