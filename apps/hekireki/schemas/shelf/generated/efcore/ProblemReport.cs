#nullable enable

using System;

namespace Shelf.Models;

public partial class ProblemReport
{
    public string Id { get; set; } = null!;

    public string Content { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Asset Asset { get; set; } = null!;

    public string AssetId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual User? Reporter { get; set; }

    public string? ReporterId { get; set; }

    public DateTime? ResolvedAt { get; set; }

    public virtual User? ResolvedBy { get; set; }

    public string? ResolvedById { get; set; }

    public virtual Note Note { get; set; } = null!;

    public string NoteId { get; set; } = null!;
}
