#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

public enum BrandKitAvailability
{
    [PgName("all")]
    All,

    [PgName("workspaces")]
    Workspaces,
}
