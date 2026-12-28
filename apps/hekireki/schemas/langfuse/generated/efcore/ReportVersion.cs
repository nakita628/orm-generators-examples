#nullable enable

using System;
using System.Collections.Generic;

namespace Langfuse.Models;

public partial class ReportVersion
{
    public string ReportId { get; set; } = null!;

    public virtual Report Report { get; set; } = null!;

    public int Version { get; set; }

    public string? AuthorId { get; set; }

    public DateTime? EditedAt { get; set; }

    public string Layout { get; set; } = "{\"kind\":\"default\"}";

    public virtual ICollection<ReportVersionDocument> Documents { get; set; } = new List<ReportVersionDocument>();
}
