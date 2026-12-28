package plunk.models

enum class ApiKeyFormat(
    val dbName: String,
) {
    LEGACY("LEGACY"),
    V1("V1"),
}
