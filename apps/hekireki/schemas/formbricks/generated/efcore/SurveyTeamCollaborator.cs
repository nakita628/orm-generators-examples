#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// A team collaborating on a survey (ADR-0117). The stored level is kept as chosen and capped by the team's
/// own workspace access when it is checked, so a team whose access is lowered and raised again gets it back.
///
/// The row references the team's access to the workspace, so losing that access removes it for good
/// (ADR-0118).
/// </summary>
public partial class SurveyTeamCollaborator
{
    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string SurveyId { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public virtual Survey Survey { get; set; } = null!;

    public string TeamId { get; set; } = null!;

    public virtual WorkspaceTeam WorkspaceTeam { get; set; } = null!;

    public SurveyCollaboratorPermission Permission { get; set; } = SurveyCollaboratorPermission.Read;
}
