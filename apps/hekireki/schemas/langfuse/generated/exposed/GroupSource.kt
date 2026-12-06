package langfuse.models

enum class GroupSource(
    val dbName: String,
) {
    SCIM("SCIM"),
    MANUAL("MANUAL"),
}
