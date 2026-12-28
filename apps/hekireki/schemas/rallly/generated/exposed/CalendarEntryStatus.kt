package rallly.models

enum class CalendarEntryStatus(
    val dbName: String,
) {
    PENDING("pending"),
    CREATED("created"),
    FAILED("failed"),
    REMOVING("removing"),
    REMOVED("removed"),
    REMOVE_FAILED("remove_failed"),
}
