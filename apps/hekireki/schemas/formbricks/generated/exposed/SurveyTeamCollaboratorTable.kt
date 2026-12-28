package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A team collaborating on a survey (ADR-0117). The stored level is kept as chosen and capped by the team's
 * own workspace access when it is checked, so a team whose access is lowered and raised again gets it back.
 *
 * The row references the team's access to the workspace, so losing that access removes it for good
 * (ADR-0118).
 */
object SurveyTeamCollaboratorTable : CompositeIdTable("\"SurveyTeamCollaborator\"") {
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val surveyId = text("surveyId").entityId()
    val workspaceId = text("workspaceId")
    val teamId = text("teamId").entityId()
    val permission =
        pgEnum("permission", "\"SurveyCollaboratorPermission\"", SurveyCollaboratorPermission.entries, SurveyCollaboratorPermission::dbName)
            .default(SurveyCollaboratorPermission.READ)
    override val primaryKey = PrimaryKey(surveyId, teamId, name = "\"SurveyTeamCollaborator_pkey\"")

    init {
        index("\"SurveyTeamCollaborator_workspaceId_teamId_idx\"", false, workspaceId, teamId)
        foreignKey(
            surveyId to SurveyTable.id,
            workspaceId to SurveyTable.workspaceId,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"SurveyTeamCollaborator_surveyId_workspaceId_fkey\"",
        )
        foreignKey(
            workspaceId to WorkspaceTeamTable.workspaceId,
            teamId to WorkspaceTeamTable.teamId,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"SurveyTeamCollaborator_workspaceId_teamId_fkey\"",
        )
    }
}
