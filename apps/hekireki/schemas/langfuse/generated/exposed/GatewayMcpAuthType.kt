package langfuse.models

enum class GatewayMcpAuthType(
    val dbName: String,
) {
    NONE("NONE"),
    API_KEY_SHARED("API_KEY_SHARED"),
    API_KEY_USER("API_KEY_USER"),
    OAUTH_USER("OAUTH_USER"),
    OAUTH_CLIENT_CREDENTIALS("OAUTH_CLIENT_CREDENTIALS"),
}
