package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A member collaborating on a survey by name, capped by their own workspace access (ADR-0117).
 *
 * The `survey_collaborator_route_*` triggers remove the row when the member loses their last route to the
 * workspace, and refuse one for a member without a route (ADR-0118).
 */
class SurveyUserCollaboratorEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<SurveyUserCollaboratorEntity>(SurveyUserCollaboratorTable)

    var createdAt by SurveyUserCollaboratorTable.createdAt
    var updatedAt by SurveyUserCollaboratorTable.updatedAt
    val surveyId by SurveyUserCollaboratorTable.surveyId
    var workspaceId by SurveyUserCollaboratorTable.workspaceId
    val userId by SurveyUserCollaboratorTable.userId
    val user by UserEntity referencedOn SurveyUserCollaboratorTable.userId
    var permission by SurveyUserCollaboratorTable.permission

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(SurveyUserCollaboratorTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
