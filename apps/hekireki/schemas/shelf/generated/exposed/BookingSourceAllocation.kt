package shelf.models

/** How a booking slice's units are attributed to source locations. */
enum class BookingSourceAllocation(
    val dbName: String,
) {
    LEGACY("LEGACY"),
    KIT("KIT"),
    AUTO("AUTO"),
    MANUAL("MANUAL"),
}
