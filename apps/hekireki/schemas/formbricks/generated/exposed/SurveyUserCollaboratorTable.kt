package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A member collaborating on a survey by name, capped by their own workspace access (ADR-0117).
 *
 * The `survey_collaborator_route_*` triggers remove the row when the member loses their last route to the
 * workspace, and refuse one for a member without a route (ADR-0118).
 */
object SurveyUserCollaboratorTable : CompositeIdTable("\"SurveyUserCollaborator\"") {
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val surveyId = text("surveyId").entityId()
    val workspaceId = text("workspaceId")
    val userId =
        reference(
            "userId",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"SurveyUserCollaborator_userId_fkey\"",
        )
    val permission =
        pgEnum("permission", "\"SurveyCollaboratorPermission\"", SurveyCollaboratorPermission.entries, SurveyCollaboratorPermission::dbName)
            .default(SurveyCollaboratorPermission.READ)
    override val primaryKey = PrimaryKey(surveyId, userId, name = "\"SurveyUserCollaborator_pkey\"")

    init {
        addIdColumn(userId)
        index("\"SurveyUserCollaborator_userId_workspaceId_idx\"", false, userId, workspaceId)
        foreignKey(
            surveyId to SurveyTable.id,
            workspaceId to SurveyTable.workspaceId,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"SurveyUserCollaborator_surveyId_workspaceId_fkey\"",
        )
    }
}
