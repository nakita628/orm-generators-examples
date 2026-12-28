#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

/// <summary>
/// A survey invite's stored status (ADR 0115). Expired is not stored: it is read from `expiresAt`.
/// </summary>
public enum SurveyInviteStatus
{
    [PgName("created")]
    Created,

    [PgName("opened")]
    Opened,

    [PgName("started")]
    Started,

    [PgName("completed")]
    Completed,

    [PgName("revoked")]
    Revoked,
}
