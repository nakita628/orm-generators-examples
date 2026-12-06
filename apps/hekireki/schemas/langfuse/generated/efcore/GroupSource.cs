#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GroupSource
{
    [PgName("SCIM")]
    Scim,

    [PgName("MANUAL")]
    Manual,
}
