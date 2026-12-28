#nullable enable

namespace Formbricks.Models;

/// <summary>
/// One instance-level cursor bounds repair scans; it carries no context or answer content.
/// </summary>
public partial class TaxonomyContextDeliveryCursor
{
    public int Id { get; set; } = 1;

    public string? LastDatasetId { get; set; }
}
