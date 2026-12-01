package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One condition of a Feedback Dataset's Dashboard Viewer access: the record field `field` equals one of
 * the viewer's values for the Member attribute (ADR-0061). `field` names a string field of the Feedback
 * Record itself or an embedded-data key. A key in use cannot be deleted (`onDelete: Restrict`).
 *
 * @property field - A Feedback Record string field id, or `ed:<key>` for an embedded-data key
 * @property attributeKey - The Member attribute matched against; null means the built-in Email
 */
object FeedbackDirectoryViewerConditionTable : IdTable<String>("\"FeedbackDirectoryViewerCondition\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val feedbackDirectoryId =
        reference(
            "feedbackDirectoryId",
            FeedbackDirectoryTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"FeedbackDirectoryViewerCondition_feedbackDirectoryId_fkey\"",
        )
    val field = text("field")
    val attributeKeyId =
        optReference(
            "attributeKeyId",
            MemberAttributeKeyTable,
            onDelete = ReferenceOption.RESTRICT,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"FeedbackDirectoryViewerCondition_attributeKeyId_fkey\"",
        )
    val order = integer("order").default(0)
    override val primaryKey = PrimaryKey(id, name = "\"FeedbackDirectoryViewerCondition_pkey\"")

    init {
        index("FeedbackDirectoryViewerCondition_feedbackDirectoryId_order_idx", false, feedbackDirectoryId, order)
        index("\"FeedbackDirectoryViewerCondition_attributeKeyId_idx\"", false, attributeKeyId)
    }
}
