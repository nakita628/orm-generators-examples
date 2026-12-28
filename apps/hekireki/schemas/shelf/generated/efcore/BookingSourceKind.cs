#nullable enable

using NpgsqlTypes;

namespace Shelf.Models;

/// <summary>
/// Where a `BookingAssetSource` row's units come from.
/// </summary>
public enum BookingSourceKind
{
    [PgName("LOCATION")]
    Location,

    [PgName("UNPLACED")]
    Unplaced,

    [PgName("UNKNOWN")]
    Unknown,

    [PgName("UNASSIGNED")]
    Unassigned,

    [PgName("KIT")]
    Kit,
}
