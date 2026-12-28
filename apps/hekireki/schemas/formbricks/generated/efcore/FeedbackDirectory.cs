#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// Represents a feedback directory (Hub tenant) owned by an organization.
/// Directories group feedback data and are assigned to workspaces for access control.
///
/// @property id - Unique identifier for the directory
/// @property name - Display name of the directory
/// @property isArchived - Soft delete flag
/// @property organization - The parent organization
/// @property workspaces - Workspaces assigned to this directory
/// </summary>
public partial class FeedbackDirectory
{
    public virtual TaxonomyContextDelivery? TaxonomyContextDelivery { get; set; }

    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public bool IsArchived { get; set; } = false;

    public string OrganizationId { get; set; } = null!;

    /// <summary>
    /// Retained when the dataset loses its last workspace; defaults only on creation.
    /// </summary>
    public string KnowledgeGraphId { get; set; } = null!;

    public virtual KnowledgeGraph KnowledgeGraph { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public virtual ICollection<FeedbackDirectoryWorkspace> Workspaces { get; set; } = new List<FeedbackDirectoryWorkspace>();

    public virtual ICollection<FeedbackSource> FeedbackSources { get; set; } = new List<FeedbackSource>();

    public virtual ICollection<Chart> Charts { get; set; } = new List<Chart>();

    /// <summary>
    /// How the Dashboard Viewer access conditions combine: every one ("all") or at least one ("any").
    /// </summary>
    public DashboardViewerAccessJoin ViewerAccessJoin { get; set; } = DashboardViewerAccessJoin.All;

    /// <summary>
    /// Dashboard Viewer access (ENG-7476, ADR-0061): with no conditions, Dashboard Viewers see every record.
    /// </summary>
    public virtual ICollection<FeedbackDirectoryViewerCondition> ViewerAccessConditions { get; set; } = new List<FeedbackDirectoryViewerCondition>();
}
