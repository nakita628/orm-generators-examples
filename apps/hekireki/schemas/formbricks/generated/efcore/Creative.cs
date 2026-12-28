#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// A feedback button, a banner or a Pop-up. Opens at most one Destination: a survey (`surveyId`), a link
/// (`linkUrl`) or, for a feedback button or a banner, a Pop-up (`popupId`), never more than one.
///
/// @property type - Fixed at creation.
/// @property content - Per-type JSON (`FeedbackButtonContent` / `BannerContent` / `PopupContent` in the v3 spec), texts keyed by locale code.
/// @property styling - Per-type JSON (`FeedbackButtonStyling` / `BannerStyling` / `PopupStyling` in the v3 spec). A Pop-up's kit is `brandKitId`, not part of the JSON.
/// @property survey - The Destination survey, in the same workspace by construction of the composite key. For a Pop-up: the survey its Survey item holds, or the one its Button opens.
/// @property brandKit - The brand kit a Pop-up wears (ADR 0109); `null` for the other types.
/// @property popup - The Pop-up a feedback button or a banner opens, in the same workspace by construction of the composite key.
/// @property delaySeconds - A Pop-up's delay before it shows; `null` or 0 is none. Pop-ups only.
/// @property showConditions - Show when (`ZShowConditions`, shared with surveys); null always shows.
/// @property autoSelectLanguage - The browser's language picks the texts' language when the site sets none; null (never chosen, as on Survey) is off.
/// </summary>
public partial class Creative
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public CreativeType Type { get; set; }

    public CreativeStatus Status { get; set; } = CreativeStatus.Draft;

    public DateTime? PublishedAt { get; set; }

    public DateTime? ArchivedAt { get; set; }

    public virtual Workspace Workspace { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public virtual User? Creator { get; set; }

    public string? CreatedBy { get; set; }

    public string Content { get; set; } = null!;

    public string Styling { get; set; } = null!;

    public string? SurveyId { get; set; }

    public virtual Survey? Survey { get; set; }

    public string? LinkUrl { get; set; }

    public virtual BrandKit? BrandKit { get; set; }

    public string? BrandKitId { get; set; }

    public string? PopupId { get; set; }

    public virtual Creative? Popup { get; set; }

    public virtual ICollection<Creative> Openers { get; set; } = new List<Creative>();

    public int? DelaySeconds { get; set; }

    public CreativeShowOn ShowOn { get; set; } = CreativeShowOn.PageView;

    public string? ShowConditions { get; set; }

    public double? DisplayPercentage { get; set; }

    public DateTime? StartAt { get; set; }

    public DateTime? EndAt { get; set; }

    public bool? AutoSelectLanguage { get; set; }

    public virtual ICollection<CreativeTrigger> Triggers { get; set; } = new List<CreativeTrigger>();

    public virtual ICollection<CreativeLanguage> Languages { get; set; } = new List<CreativeLanguage>();

    public virtual ICollection<CreativeDailyStat> DailyStats { get; set; } = new List<CreativeDailyStat>();

    public virtual ICollection<CreativeDailyPageStat> DailyPageStats { get; set; } = new List<CreativeDailyPageStat>();
}
