package rallly.models

/** When participants can see how many votes each option has. */
enum class ResultsVisibility(
    val dbName: String,
) {
    ALWAYS("always"),
    AFTER_RESPONSE("afterResponse"),
    NEVER("never"),
}
