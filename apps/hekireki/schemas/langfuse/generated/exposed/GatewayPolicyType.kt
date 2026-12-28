package langfuse.models

enum class GatewayPolicyType(
    val dbName: String,
) {
    MODEL_ACCESS("MODEL_ACCESS"),
    MODEL_RATE_LIMIT("MODEL_RATE_LIMIT"),
    MCP_ACCESS("MCP_ACCESS"),
}
