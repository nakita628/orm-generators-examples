package formbricks.models

enum class ContactDirectoryMatchingKey(
    val dbName: String,
) {
    EMAIL("email"),
    USER_ID("userId"),
}
