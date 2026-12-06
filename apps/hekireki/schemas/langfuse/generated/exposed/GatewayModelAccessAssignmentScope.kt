package langfuse.models

enum class GatewayModelAccessAssignmentScope(
    val dbName: String,
) {
    ORGANIZATION("ORGANIZATION"),
    GROUP("GROUP"),
    USER("USER"),
    API_KEY("API_KEY"),
}
