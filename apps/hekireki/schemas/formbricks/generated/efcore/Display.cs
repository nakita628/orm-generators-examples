#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// Records when a survey is shown to a user.
/// Tracks survey display history and response status.
///
/// @property id - Unique identifier for the display event
/// @property survey - The survey that was displayed
/// @property contact - The contact who saw the survey
/// @property response - The associated response if one exists
/// @property creativeId - The creative that opened the survey. No foreign key, so the record survives the creative's deletion.
/// </summary>
public partial class Display
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Survey Survey { get; set; } = null!;

    public string SurveyId { get; set; } = null!;

    public virtual Contact? Contact { get; set; }

    public string? ContactId { get; set; }

    public virtual Response? Response { get; set; }

    public string? CreativeId { get; set; }

    /// <summary>
    /// The distribution whose link showed the survey (ADR 0113): its opens. Cleared when the distribution
    /// is deleted. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT).
    /// </summary>
    public virtual Distribution? Distribution { get; set; }

    public string? DistributionId { get; set; }

    /// <summary>
    /// The `source` link parameter of the link that showed the survey, kept only with a distribution: a
    /// Social post's network, so its opens split by network like its responses (`meta.source`). Null on
    /// opens from before it was kept. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT).
    /// </summary>
    public string? Source { get; set; }
}
