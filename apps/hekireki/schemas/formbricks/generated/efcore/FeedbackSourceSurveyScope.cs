#nullable enable

namespace Formbricks.Models;

/// <summary>
/// Question selection for one survey, retained when it has no eligible elements.
/// Reconciliation reads this scope. FeedbackSource.elementScope is a summary for legacy readers.
/// </summary>
public partial class FeedbackSourceSurveyScope
{
    public string WorkspaceId { get; set; } = null!;

    public string FeedbackSourceId { get; set; } = null!;

    public string SurveyId { get; set; } = null!;

    public FeedbackSourceElementScope ElementScope { get; set; } = FeedbackSourceElementScope.Specific;

    public virtual FeedbackSource FeedbackSource { get; set; } = null!;

    public virtual Survey Survey { get; set; } = null!;
}
