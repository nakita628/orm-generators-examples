#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

public enum BrandKitLogoPlacement
{
    [PgName("topLeft")]
    TopLeft,

    [PgName("topCenter")]
    TopCenter,

    [PgName("topRight")]
    TopRight,

    [PgName("card")]
    Card,
}
