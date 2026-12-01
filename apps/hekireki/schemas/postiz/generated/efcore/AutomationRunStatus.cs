#nullable enable

using NpgsqlTypes;

namespace Postiz.Models;

public enum AutomationRunStatus
{
    [PgName("QUEUED")]
    Queued,

    [PgName("SENT")]
    Sent,

    [PgName("SKIPPED")]
    Skipped,

    [PgName("FAILED")]
    Failed,
}
