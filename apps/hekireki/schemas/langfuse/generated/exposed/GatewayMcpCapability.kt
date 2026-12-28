package langfuse.models

enum class GatewayMcpCapability(
    val dbName: String,
) {
    TOOLS("TOOLS"),
    PROMPTS("PROMPTS"),
    RESOURCES("RESOURCES"),
}
