package langfuse.models

enum class GatewayReasoningLevel(
    val dbName: String,
) {
    MINIMAL("MINIMAL"),
    LOW("LOW"),
    MEDIUM("MEDIUM"),
    HIGH("HIGH"),
    XHIGH("XHIGH"),
    MAX("MAX"),
}
