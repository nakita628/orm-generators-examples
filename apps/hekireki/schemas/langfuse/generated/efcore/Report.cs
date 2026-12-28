#nullable enable

using System;
using System.Collections.Generic;

namespace Langfuse.Models;

public partial class Report
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public virtual Project Project { get; set; } = null!;

    public string? OwnerId { get; set; }

    public virtual User? Owner { get; set; }

    public ReportVisibility Visibility { get; set; } = ReportVisibility.Private;

    public string Title { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ICollection<ReportVersion> Versions { get; set; } = new List<ReportVersion>();
}
