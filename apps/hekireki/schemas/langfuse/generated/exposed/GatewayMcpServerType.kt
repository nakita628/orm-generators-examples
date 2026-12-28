package langfuse.models

enum class GatewayMcpServerType(
    val dbName: String,
) {
    REMOTE("REMOTE"),
    VIRTUAL("VIRTUAL"),
}
