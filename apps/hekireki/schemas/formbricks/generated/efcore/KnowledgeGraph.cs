#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// Organization-owned business context. A revision is a complete snapshot, never a partial import.
/// </summary>
public partial class KnowledgeGraph
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string Name { get; set; } = null!;

    public int Revision { get; set; } = 1;

    public string Document { get; set; } = "{\"schemaVersion\":1,\"sections\":[]}";

    public bool IsDefault { get; set; } = false;

    public string? CreationKey { get; set; }

    public string? CreationHash { get; set; }

    public DateTime? ArchivedAt { get; set; }

    public virtual ICollection<KnowledgeGraphRevision> Revisions { get; set; } = new List<KnowledgeGraphRevision>();

    public virtual ICollection<Workspace> Workspaces { get; set; } = new List<Workspace>();

    public virtual ICollection<FeedbackDirectory> Datasets { get; set; } = new List<FeedbackDirectory>();
}
