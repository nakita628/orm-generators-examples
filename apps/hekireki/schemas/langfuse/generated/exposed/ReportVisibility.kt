package langfuse.models

enum class ReportVisibility(
    val dbName: String,
) {
    PRIVATE("PRIVATE"),
    PROJECT("PROJECT"),
}
