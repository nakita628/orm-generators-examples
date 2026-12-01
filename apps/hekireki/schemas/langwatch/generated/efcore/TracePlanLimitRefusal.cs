#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// Ingestion batches refused for the plan limit, one row per project and UTC day, owned by trace.
/// </summary>
public partial class TracePlanLimitRefusal
{
    public string ProjectId { get; set; } = null!;

    public DateOnly Day { get; set; }

    public int Refusals { get; set; } = 0;

    public DateTime UpdatedAt { get; set; }
}
