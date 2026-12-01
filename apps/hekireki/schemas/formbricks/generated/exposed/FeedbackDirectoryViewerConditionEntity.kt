package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One condition of a Feedback Dataset's Dashboard Viewer access: the record field `field` equals one of
 * the viewer's values for the Member attribute (ADR-0061). `field` names a string field of the Feedback
 * Record itself or an embedded-data key. A key in use cannot be deleted (`onDelete: Restrict`).
 *
 * @property field - A Feedback Record string field id, or `ed:<key>` for an embedded-data key
 * @property attributeKey - The Member attribute matched against; null means the built-in Email
 */
class FeedbackDirectoryViewerConditionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, FeedbackDirectoryViewerConditionEntity>(FeedbackDirectoryViewerConditionTable)

    var createdAt by FeedbackDirectoryViewerConditionTable.createdAt
    var feedbackDirectory by FeedbackDirectoryEntity referencedOn FeedbackDirectoryViewerConditionTable.feedbackDirectoryId
    var feedbackDirectoryId by FeedbackDirectoryViewerConditionTable.feedbackDirectoryId
    var field by FeedbackDirectoryViewerConditionTable.field
    var attributeKey by MemberAttributeKeyEntity optionalReferencedOn FeedbackDirectoryViewerConditionTable.attributeKeyId
    var attributeKeyId by FeedbackDirectoryViewerConditionTable.attributeKeyId
    var order by FeedbackDirectoryViewerConditionTable.order
}
