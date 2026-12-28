#nullable enable

using NpgsqlTypes;

namespace Shelf.Models;

/// <summary>
/// How a booking slice's units are attributed to source locations.
/// </summary>
public enum BookingSourceAllocation
{
    [PgName("LEGACY")]
    Legacy,

    [PgName("KIT")]
    Kit,

    [PgName("AUTO")]
    Auto,

    [PgName("MANUAL")]
    Manual,
}
