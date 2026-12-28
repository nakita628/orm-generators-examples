#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// Immutable context versions, including the initial empty graph. Written in the graph transaction.
/// </summary>
public partial class KnowledgeGraphRevision
{
    public string GraphId { get; set; } = null!;

    public virtual KnowledgeGraph Graph { get; set; } = null!;

    public int Revision { get; set; }

    public DateTime CreatedAt { get; set; }

    public string Document { get; set; } = null!;
}
