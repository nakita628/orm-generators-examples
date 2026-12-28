package langfuse.models

enum class BlobStorageIntegrationScope(
    val dbName: String,
) {
    PROJECT("PROJECT"),
    ORGANIZATION("ORGANIZATION"),
}
