#nullable enable

using NpgsqlTypes;

namespace Plunk.Models;

public enum ApiKeyFormat
{
    [PgName("LEGACY")]
    Legacy,

    [PgName("V1")]
    V1,
}
