package langfuse.models

enum class EncryptionKeyStatus(
    val dbName: String,
) {
    ACTIVE("ACTIVE"),
    DECRYPT_ONLY("DECRYPT_ONLY"),
}
