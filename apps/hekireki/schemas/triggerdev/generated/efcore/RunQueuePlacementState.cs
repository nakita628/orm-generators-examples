#nullable enable

using NpgsqlTypes;

namespace Trigger.Models;

public enum RunQueuePlacementState
{
    [PgName("PLACING")]
    Placing,

    [PgName("STABLE")]
    Stable,

    [PgName("MOVING")]
    Moving,

    [PgName("RETIRED")]
    Retired,
}
