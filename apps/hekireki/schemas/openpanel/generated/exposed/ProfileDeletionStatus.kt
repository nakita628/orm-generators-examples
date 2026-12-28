package openpanel.models

enum class ProfileDeletionStatus(
    val dbName: String,
) {
    PENDING("pending"),
    HIDDEN("hidden"),
    DONE("done"),
}
