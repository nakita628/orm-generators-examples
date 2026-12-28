package formbricks.models

/**
 * Where a survey invite was made: through the Invites API (or its MCP tools) or by a workflow's Create
 * invite step.
 */
enum class SurveyInviteSource(
    val dbName: String,
) {
    API("api"),
    WORKFLOW("workflow"),
}
