#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

public enum DashboardViewerAccessJoin
{
    [PgName("all")]
    All,

    [PgName("any")]
    Any,
}
