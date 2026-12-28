package shelf.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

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
object BookingDispositionShareTable : IdTable<String>("\"BookingDispositionShare\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId = text("organizationId")
    val consumptionLogId = text("consumptionLogId")
    val bookingId = text("bookingId")
    val assetId = text("assetId")
    val bookingAssetId = text("bookingAssetId").nullable()
    val bookingAssetSourceId = text("bookingAssetSourceId").nullable()
    val quantity = integer("quantity")
    val origin = pgEnum("origin", "\"DispositionShareOrigin\"", DispositionShareOrigin.entries, DispositionShareOrigin::dbName)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"BookingDispositionShare_pkey\"")

    init {
        index("\"BookingDispositionShare_consumptionLogId_idx\"", false, consumptionLogId)
        index("\"BookingDispositionShare_bookingAssetSourceId_idx\"", false, bookingAssetSourceId)
        index("\"BookingDispositionShare_bookingAssetId_idx\"", false, bookingAssetId)
        index("\"BookingDispositionShare_bookingId_assetId_idx\"", false, bookingId, assetId)
        index("\"BookingDispositionShare_assetId_idx\"", false, assetId)
        index("\"BookingDispositionShare_organizationId_idx\"", false, organizationId)
    }
}
