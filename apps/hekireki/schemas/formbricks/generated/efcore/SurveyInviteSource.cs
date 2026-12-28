#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

/// <summary>
/// Where a survey invite was made: through the Invites API (or its MCP tools) or by a workflow's Create
/// invite step.
/// </summary>
public enum SurveyInviteSource
{
    [PgName("api")]
    Api,

    [PgName("workflow")]
    Workflow,
}
