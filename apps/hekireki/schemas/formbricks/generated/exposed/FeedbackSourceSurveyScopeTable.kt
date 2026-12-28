package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable

/**
 * Question selection for one survey, retained when it has no eligible elements.
 * Reconciliation reads this scope. FeedbackSource.elementScope is a summary for legacy readers.
 */
object FeedbackSourceSurveyScopeTable : CompositeIdTable("\"FeedbackSourceSurveyScope\"") {
    val workspaceId = text("workspaceId").entityId()
    val feedbackSourceId = text("feedback_source_id").entityId()
    val surveyId = text("surveyId").entityId()
    val elementScope =
        pgEnum("elementScope", "\"FeedbackSourceElementScope\"", FeedbackSourceElementScope.entries, FeedbackSourceElementScope::dbName)
            .default(FeedbackSourceElementScope.SPECIFIC)
    override val primaryKey = PrimaryKey(workspaceId, feedbackSourceId, surveyId, name = "\"FeedbackSourceSurveyScope_pkey\"")

    init {
        index("\"FeedbackSourceSurveyScope_surveyId_workspaceId_idx\"", false, surveyId, workspaceId)
        foreignKey(
            feedbackSourceId to FeedbackSourceTable.id,
            workspaceId to FeedbackSourceTable.workspaceId,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"FeedbackSourceSurveyScope_feedback_source_id_workspaceId_fkey\"",
        )
        foreignKey(
            surveyId to SurveyTable.id,
            workspaceId to SurveyTable.workspaceId,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"FeedbackSourceSurveyScope_surveyId_workspaceId_fkey\"",
        )
    }
}
