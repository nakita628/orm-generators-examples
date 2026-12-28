#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// A member collaborating on a survey by name, capped by their own workspace access (ADR-0117).
///
/// The `survey_collaborator_route_*` triggers remove the row when the member loses their last route to the
/// workspace, and refuse one for a member without a route (ADR-0118).
/// </summary>
public partial class SurveyUserCollaborator
{
    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string SurveyId { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public virtual Survey Survey { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public virtual User User { get; set; } = null!;

    public SurveyCollaboratorPermission Permission { get; set; } = SurveyCollaboratorPermission.Read;
}
