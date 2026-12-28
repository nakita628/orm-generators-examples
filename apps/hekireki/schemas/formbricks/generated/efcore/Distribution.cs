#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// One way a link survey is shared, with its own link (`/s/{id}`, ADR 0114), settings and numbers.
///
/// Every link survey has exactly one Survey link (`isSurveyLink`), which keeps the address `/s/{surveyId}`
/// and can't be archived or deleted. The `distribution_survey_link` trigger on "Survey" creates it when a
/// link survey is inserted or switched to link, and copies the survey's link settings onto it whenever they
/// change, so every writer (the app, seeds, the previous release's pods) keeps it in step. At most one per
/// survey is enforced by the partial unique index "Distribution_surveyId_survey_link_key" (migration only:
/// `@@unique` has no `where`).
///
/// @property access - "Only people with an invite" replaces the survey's `singleUse.enabled`
/// @property pin - stored as the survey's was: four digits, plain text, never sent to the browser
/// @property slug - the pretty URL, unique instance-wide
/// @property config - type-specific settings
/// </summary>
public partial class Distribution
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public DistributionType Type { get; set; }

    public DistributionStatus Status { get; set; } = DistributionStatus.Draft;

    public bool IsSurveyLink { get; set; } = false;

    public virtual Survey Survey { get; set; } = null!;

    public string SurveyId { get; set; } = null!;

    public virtual Workspace Workspace { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public DistributionAccess Access { get; set; } = DistributionAccess.Anyone;

    public string? Pin { get; set; }

    public bool IsVerifyEmailEnabled { get; set; } = false;

    /// <summary>
    /// [SurveyRecaptcha]
    /// </summary>
    public string? Recaptcha { get; set; } = "{\"enabled\": false, \"threshold\":0.1}";

    /// <summary>
    /// [SurveyLinkMetadata]
    /// </summary>
    public string Metadata { get; set; } = "{}";

    public string? Slug { get; set; }

    public string Config { get; set; } = "{}";

    public virtual ICollection<Response> Responses { get; set; } = new List<Response>();

    public virtual ICollection<Display> Displays { get; set; } = new List<Display>();

    public virtual ICollection<SurveyInvite> Invites { get; set; } = new List<SurveyInvite>();
}
