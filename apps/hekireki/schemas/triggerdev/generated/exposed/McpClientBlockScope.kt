package triggerdev.models

enum class McpClientBlockScope(
    val dbName: String,
) {
    CONNECTION("CONNECTION"),
    ORGANIZATION_CLIENT("ORGANIZATION_CLIENT"),
}
