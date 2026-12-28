package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A team collaborating on a survey (ADR-0117). The stored level is kept as chosen and capped by the team's
 * own workspace access when it is checked, so a team whose access is lowered and raised again gets it back.
 *
 * The row references the team's access to the workspace, so losing that access removes it for good
 * (ADR-0118).
 */
class SurveyTeamCollaboratorEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<SurveyTeamCollaboratorEntity>(SurveyTeamCollaboratorTable)

    var createdAt by SurveyTeamCollaboratorTable.createdAt
    var updatedAt by SurveyTeamCollaboratorTable.updatedAt
    val surveyId by SurveyTeamCollaboratorTable.surveyId
    var workspaceId by SurveyTeamCollaboratorTable.workspaceId
    val teamId by SurveyTeamCollaboratorTable.teamId
    val workspaceTeam by WorkspaceTeamEntity referencedOn SurveyTeamCollaboratorTable
    var permission by SurveyTeamCollaboratorTable.permission

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(SurveyTeamCollaboratorTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
