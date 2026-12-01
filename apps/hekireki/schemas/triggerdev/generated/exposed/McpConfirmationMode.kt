package triggerdev.models

enum class McpConfirmationMode(
    val dbName: String,
) {
    ASK("ASK"),
    SKIP("SKIP"),
}
