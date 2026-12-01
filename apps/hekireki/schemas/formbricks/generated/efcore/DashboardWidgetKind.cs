#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

public enum DashboardWidgetKind
{
    [PgName("chart")]
    Chart,

    [PgName("image")]
    Image,

    [PgName("text")]
    Text,

    [PgName("separator")]
    Separator,
}
