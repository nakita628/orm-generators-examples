#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// The digest's one settings row. `armed` is unread, kept until a later drop (digest ADR-006).
/// </summary>
public partial class DigestSettings
{
    public string Id { get; set; } = "singleton";

    public bool Armed { get; set; } = false;

    public string? LastPlannedWeek { get; set; }

    public DateTime UpdatedAt { get; set; }
}
