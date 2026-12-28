#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

/// <summary>
/// Who may read a survey. `workspace` is everyone with workspace access (the behaviour before ENG-3282);
/// `restricted` is the owner, the survey's collaborators, and the organization's owners and managers.
/// </summary>
public enum SurveyVisibility
{
    [PgName("restricted")]
    Restricted,

    [PgName("workspace")]
    Workspace,
}
