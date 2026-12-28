package shelf.models

/** Where a `BookingAssetSource` row's units come from. */
enum class BookingSourceKind(
    val dbName: String,
) {
    LOCATION("LOCATION"),
    UNPLACED("UNPLACED"),
    UNKNOWN("UNKNOWN"),
    UNASSIGNED("UNASSIGNED"),
    KIT("KIT"),
}
