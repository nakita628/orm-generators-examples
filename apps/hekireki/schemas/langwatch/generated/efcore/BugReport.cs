#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

public partial class BugReport
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public string Source { get; set; } = null!;

    public string Kind { get; set; } = null!;

    public string Title { get; set; } = null!;

    public string? Summary { get; set; }

    public string? SessionData { get; set; }

    public bool SessionTruncated { get; set; } = false;

    public string? Agent { get; set; }

    public string? ContactEmail { get; set; }

    public string? CliVersion { get; set; }

    public string? LinkedProjectId { get; set; }

    public string? Metadata { get; set; }

    /// <summary>
    /// Intake screening: "ok" or "suspicious"; null on reports filed before screening.
    /// </summary>
    public string? ScreeningVerdict { get; set; }

    public List<string>? ScreeningReasons { get; set; } = new List<string>();

    /// <summary>
    /// A hash of the caller's rate-limit bucket, never the address.
    /// </summary>
    public string? CallerBucket { get; set; }

    /// <summary>
    /// A hash of the title's shape (case, digits, punctuation and spacing collapsed).
    /// </summary>
    public string? TitleFingerprint { get; set; }
}
