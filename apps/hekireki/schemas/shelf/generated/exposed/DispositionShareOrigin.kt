package shelf.models

/** How a `BookingDispositionShare` row was made. Audit only. */
enum class DispositionShareOrigin(
    val dbName: String,
) {
    SEEDED("SEEDED"),
    RECORDED("RECORDED"),
    OVERFLOW("OVERFLOW"),
}
