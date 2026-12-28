#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

/// <summary>
/// Who may answer through a distribution's own link. Invite links answer either way (ADR 0116).
/// </summary>
public enum DistributionAccess
{
    [PgName("anyone")]
    Anyone,

    [PgName("invite_only")]
    InviteOnly,
}
