package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/**
 * Question selection for one survey, retained when it has no eligible elements.
 * Reconciliation reads this scope. FeedbackSource.elementScope is a summary for legacy readers.
 */
class FeedbackSourceSurveyScopeEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<FeedbackSourceSurveyScopeEntity>(FeedbackSourceSurveyScopeTable)

    val workspaceId by FeedbackSourceSurveyScopeTable.workspaceId
    val feedbackSourceId by FeedbackSourceSurveyScopeTable.feedbackSourceId
    val surveyId by FeedbackSourceSurveyScopeTable.surveyId
    var elementScope by FeedbackSourceSurveyScopeTable.elementScope
}
