#nullable enable

namespace Langfuse.Models;

public partial class ReportVersionDocument
{
    public string ReportId { get; set; } = null!;

    public string DocumentId { get; set; } = null!;

    public int Version { get; set; }

    public virtual ReportVersion ReportVersion { get; set; } = null!;

    public string Title { get; set; } = null!;

    public string Properties { get; set; } = "{}";

    public string Blocks { get; set; } = null!;

    /// <summary>
    /// Tombstone: if this is the latest row at or before the requested revision,
    /// omit the document rather than falling back to an older row.
    /// </summary>
    public bool Deleted { get; set; } = false;
}
