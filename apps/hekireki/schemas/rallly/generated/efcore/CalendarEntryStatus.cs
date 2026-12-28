#nullable enable

using NpgsqlTypes;

namespace Rallly.Models;

public enum CalendarEntryStatus
{
    [PgName("pending")]
    Pending,

    [PgName("created")]
    Created,

    [PgName("failed")]
    Failed,

    [PgName("removing")]
    Removing,

    [PgName("removed")]
    Removed,

    [PgName("remove_failed")]
    RemoveFailed,
}
