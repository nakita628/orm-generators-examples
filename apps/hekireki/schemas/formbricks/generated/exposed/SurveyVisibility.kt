package formbricks.models

/**
 * Who may read a survey. `workspace` is everyone with workspace access (the behaviour before ENG-3282);
 * `restricted` is the owner, the survey's collaborators, and the organization's owners and managers.
 */
enum class SurveyVisibility(
    val dbName: String,
) {
    RESTRICTED("restricted"),
    WORKSPACE("workspace"),
}
