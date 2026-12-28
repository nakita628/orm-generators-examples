#nullable enable

using System;

namespace Shelf.Models;

/// <summary>
/// *
/// * One source of a converted booking slice: how many of the slice's units are
/// * planned from, out from and released from one source (a location, the
/// * unplaced units, an unknown origin, no source yet, or the slice's kit).
/// * Kind rules: `locationId` is set if and only if `kind` is LOCATION. Counters
/// * are never negative and `outQuantity + releasedQuantity &lt;= quantity`.
/// * Derived values: pending = `quantity - releasedQuantity - outQuantity`,
/// * history = `dispatchedTotal - outQuantity` = the shares on this row.
/// * Every column is a plain scalar with no Prisma `@relation`, because one more
/// * relation on `BookingAsset` (its grandparent `Booking` is a hub) or a
/// * back-relation on `Location` / `Organization` pushes the extended client's
/// * generics past TypeScript's recursion limit (TS2321). The migration SQL
/// * creates the foreign keys (`bookingAssetId` CASCADE, `locationId` NO ACTION,
/// * `organizationId` CASCADE), the CHECK constraints and the unique key
/// * `BookingAssetSource_slice_kind_location_key` on
/// * `(bookingAssetId, kind, locationId) NULLS NOT DISTINCT`, which Prisma
/// * cannot express. The foreign keys and the unique key are registered in
/// * `src/protected-indexes.ts`. Prisma does not model CHECK constraints and
/// * its schema diffs leave them alone, so they are not registered.
/// *
/// * Deferred constraint triggers, in raw SQL only (migration
/// * `20261112100100_booking_source_contract`), check the source contract at
/// * commit for every writer of `BookingAsset`, `BookingAssetSource`,
/// * `BookingDispositionShare` and `ConsumptionLog` (checks 1 to 10, listed at
/// * the top of that migration): for example a converted slice's rows sum to
/// * its quantity and its dispatches, and every disposition log of a converted
/// * group is fully shared. A write that breaks one fails the whole
/// * transaction. Read that migration before changing how any of those four
/// * tables is written.
/// </summary>
public partial class BookingAssetSource
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string BookingAssetId { get; set; } = null!;

    public BookingSourceKind Kind { get; set; }

    public string? LocationId { get; set; }

    public int Quantity { get; set; }

    public int OutQuantity { get; set; } = 0;

    public int ReleasedQuantity { get; set; } = 0;

    public int DispatchedTotal { get; set; } = 0;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
