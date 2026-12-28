package shelf.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * *
 * * Quantity-level attribution of a disposition log in a converted
 * * (booking, asset) group: `quantity` units of `consumptionLogId` count against
 * * slice `bookingAssetId` and its source row `bookingAssetSourceId`.
 * * Every disposition log of a converted group is fully shared (the shares sum
 * * to the log's quantity). `bookingAssetId` NULL is an orphaned share: its
 * * slice was removed, or at conversion the quantity fitted no slice. It counts
 * * against nobody and is never redistributed. Several rows may carry the same
 * * (log, slice, source) tuple, so there is deliberately no uniqueness on it.
 * * Plain scalar columns with no Prisma `@relation`, for the same TS2321 reason
 * * as `BookingAssetSource`. The migration SQL creates the foreign keys
 * * (`consumptionLogId`, `bookingId`, `assetId`, `organizationId` CASCADE;
 * * `bookingAssetId`, `bookingAssetSourceId` SET NULL) and the `quantity > 0`
 * * CHECK; the foreign keys are registered in `src/protected-indexes.ts`.
 */
class BookingDispositionShareEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, BookingDispositionShareEntity>(BookingDispositionShareTable)

    var organizationId by BookingDispositionShareTable.organizationId
    var consumptionLogId by BookingDispositionShareTable.consumptionLogId
    var bookingId by BookingDispositionShareTable.bookingId
    var assetId by BookingDispositionShareTable.assetId
    var bookingAssetId by BookingDispositionShareTable.bookingAssetId
    var bookingAssetSourceId by BookingDispositionShareTable.bookingAssetSourceId
    var quantity by BookingDispositionShareTable.quantity
    var origin by BookingDispositionShareTable.origin
    var createdAt by BookingDispositionShareTable.createdAt
}
