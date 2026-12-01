package postiz.models

enum class AutomationRunStatus(
    val dbName: String,
) {
    QUEUED("QUEUED"),
    SENT("SENT"),
    SKIPPED("SKIPPED"),
    FAILED("FAILED"),
}
