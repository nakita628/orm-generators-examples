package formbricks.models

enum class DashboardWidgetKind(
    val dbName: String,
) {
    CHART("chart"),
    IMAGE("image"),
    TEXT("text"),
    SEPARATOR("separator"),
}
