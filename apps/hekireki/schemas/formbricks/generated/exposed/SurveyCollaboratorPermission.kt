package formbricks.models

/**
 * A collaborator's level on a survey: `read` views it and its responses, `write` also edits, archives and
 * deletes it. Neither changes its visibility or its collaborators.
 */
enum class SurveyCollaboratorPermission(
    val dbName: String,
) {
    READ("read"),
    WRITE("write"),
}
