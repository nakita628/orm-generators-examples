package shelf.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * *
 * * One source of a converted booking slice: how many of the slice's units are
 * * planned from, out from and released from one source (a location, the
 * * unplaced units, an unknown origin, no source yet, or the slice's kit).
 * * Kind rules: `locationId` is set if and only if `kind` is LOCATION. Counters
 * * are never negative and `outQuantity + releasedQuantity <= quantity`.
 * * Derived values: pending = `quantity - releasedQuantity - outQuantity`,
 * * history = `dispatchedTotal - outQuantity` = the shares on this row.
 * * Every column is a plain scalar with no Prisma `@relation`, because one more
 * * relation on `BookingAsset` (its grandparent `Booking` is a hub) or a
 * * back-relation on `Location` / `Organization` pushes the extended client's
 * * generics past TypeScript's recursion limit (TS2321). The migration SQL
 * * creates the foreign keys (`bookingAssetId` CASCADE, `locationId` NO ACTION,
 * * `organizationId` CASCADE), the CHECK constraints and the unique key
 * * `BookingAssetSource_slice_kind_location_key` on
 * * `(bookingAssetId, kind, locationId) NULLS NOT DISTINCT`, which Prisma
 * * cannot express. The foreign keys and the unique key are registered in
 * * `src/protected-indexes.ts`. Prisma does not model CHECK constraints and
 * * its schema diffs leave them alone, so they are not registered.
 * *
 * * Deferred constraint triggers, in raw SQL only (migration
 * * `20261112100100_booking_source_contract`), check the source contract at
 * * commit for every writer of `BookingAsset`, `BookingAssetSource`,
 * * `BookingDispositionShare` and `ConsumptionLog` (checks 1 to 10, listed at
 * * the top of that migration): for example a converted slice's rows sum to
 * * its quantity and its dispatches, and every disposition log of a converted
 * * group is fully shared. A write that breaks one fails the whole
 * * transaction. Read that migration before changing how any of those four
 * * tables is written.
 */
object BookingAssetSourceTable : IdTable<String>("\"BookingAssetSource\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId = text("organizationId")
    val bookingAssetId = text("bookingAssetId")
    val kind = pgEnum("kind", "\"BookingSourceKind\"", BookingSourceKind.entries, BookingSourceKind::dbName)
    val locationId = text("locationId").nullable()
    val quantity = integer("quantity")
    val outQuantity = integer("outQuantity").default(0)
    val releasedQuantity = integer("releasedQuantity").default(0)
    val dispatchedTotal = integer("dispatchedTotal").default(0)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"BookingAssetSource_pkey\"")

    init {
        index("\"BookingAssetSource_locationId_idx\"", false, locationId)
        index("\"BookingAssetSource_organizationId_locationId_idx\"", false, organizationId, locationId)
    }
}
