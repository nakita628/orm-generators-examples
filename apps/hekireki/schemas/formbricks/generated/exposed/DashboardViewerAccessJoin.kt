package formbricks.models

enum class DashboardViewerAccessJoin(
    val dbName: String,
) {
    ALL("all"),
    ANY("any"),
}
