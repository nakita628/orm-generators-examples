#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

/// <summary>
/// A collaborator's level on a survey: `read` views it and its responses, `write` also edits, archives and
/// deletes it. Neither changes its visibility or its collaborators.
/// </summary>
public enum SurveyCollaboratorPermission
{
    [PgName("read")]
    Read,

    [PgName("write")]
    Write,
}
