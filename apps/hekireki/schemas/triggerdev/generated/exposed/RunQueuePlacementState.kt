package triggerdev.models

enum class RunQueuePlacementState(
    val dbName: String,
) {
    PLACING("PLACING"),
    STABLE("STABLE"),
    MOVING("MOVING"),
    RETIRED("RETIRED"),
}
