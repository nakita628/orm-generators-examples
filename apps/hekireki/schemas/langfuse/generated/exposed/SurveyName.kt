package langfuse.models

enum class SurveyName(
    val dbName: String,
) {
    ORG_ONBOARDING("org_onboarding"),
    USER_ONBOARDING("user_onboarding"),
    ORG_CANCELLATION("org_cancellation"),
}
