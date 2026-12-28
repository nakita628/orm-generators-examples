package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object LiteLLMArtifactCommentTableTable : CompositeIdTable("\"LiteLLM_ArtifactCommentTable\"") {
    val artifactId =
        reference(
            "artifact_id",
            LiteLLMArtifactTableTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ArtifactCommentTable_artifact_id_fkey\"",
        )
    val commentId = text("comment_id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val userId =
        optReference(
            "user_id",
            LiteLLMUserTableTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ArtifactCommentTable_user_id_fkey\"",
        )
    val parentId = text("parent_id").nullable()
    val body = text("body").nullable()
    val contentHash = text("content_hash").nullable()
    val quoteStart = integer("quote_start").nullable()
    val quoteEnd = integer("quote_end").nullable()
    val quote = text("quote").nullable()
    val resolved = bool("resolved").default(false)
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(artifactId, commentId, name = "\"LiteLLM_ArtifactCommentTable_pkey\"")

    init {
        addIdColumn(artifactId)
        index("artifact_comment_thread_idx", false, artifactId, parentId, createdAt)
        index("\"LiteLLM_ArtifactCommentTable_user_id_idx\"", false, userId)
        foreignKey(
            artifactId to LiteLLMArtifactCommentTableTable.artifactId,
            parentId to LiteLLMArtifactCommentTableTable.commentId,
            onDelete = ReferenceOption.NO_ACTION,
            onUpdate = ReferenceOption.NO_ACTION,
            name = "\"LiteLLM_ArtifactCommentTable_artifact_id_parent_id_fkey\"",
        )
    }
}
