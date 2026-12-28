#nullable enable

using System;

namespace Shelf.Models;

/// <summary>
/// *
/// * Quantity-level attribution of a disposition log in a converted
/// * (booking, asset) group: `quantity` units of `consumptionLogId` count against
/// * slice `bookingAssetId` and its source row `bookingAssetSourceId`.
/// * Every disposition log of a converted group is fully shared (the shares sum
/// * to the log's quantity). `bookingAssetId` NULL is an orphaned share: its
/// * slice was removed, or at conversion the quantity fitted no slice. It counts
/// * against nobody and is never redistributed. Several rows may carry the same
/// * (log, slice, source) tuple, so there is deliberately no uniqueness on it.
/// * Plain scalar columns with no Prisma `@relation`, for the same TS2321 reason
/// * as `BookingAssetSource`. The migration SQL creates the foreign keys
/// * (`consumptionLogId`, `bookingId`, `assetId`, `organizationId` CASCADE;
/// * `bookingAssetId`, `bookingAssetSourceId` SET NULL) and the `quantity &gt; 0`
/// * CHECK; the foreign keys are registered in `src/protected-indexes.ts`.
/// </summary>
public partial class BookingDispositionShare
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string ConsumptionLogId { get; set; } = null!;

    public string BookingId { get; set; } = null!;

    public string AssetId { get; set; } = null!;

    public string? BookingAssetId { get; set; }

    public string? BookingAssetSourceId { get; set; }

    public int Quantity { get; set; }

    public DispositionShareOrigin Origin { get; set; }

    public DateTime CreatedAt { get; set; }
}
