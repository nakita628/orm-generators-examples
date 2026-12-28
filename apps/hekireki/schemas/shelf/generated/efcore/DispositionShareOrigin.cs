#nullable enable

using NpgsqlTypes;

namespace Shelf.Models;

/// <summary>
/// How a `BookingDispositionShare` row was made. Audit only.
/// </summary>
public enum DispositionShareOrigin
{
    [PgName("SEEDED")]
    Seeded,

    [PgName("RECORDED")]
    Recorded,

    [PgName("OVERFLOW")]
    Overflow,
}
