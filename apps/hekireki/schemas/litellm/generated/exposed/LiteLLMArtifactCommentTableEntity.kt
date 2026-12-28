package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class LiteLLMArtifactCommentTableEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<LiteLLMArtifactCommentTableEntity>(LiteLLMArtifactCommentTableTable)

    val artifactId by LiteLLMArtifactCommentTableTable.artifactId
    val commentId by LiteLLMArtifactCommentTableTable.commentId
    var userId by LiteLLMArtifactCommentTableTable.userId
    var parentId by LiteLLMArtifactCommentTableTable.parentId
    var body by LiteLLMArtifactCommentTableTable.body
    var contentHash by LiteLLMArtifactCommentTableTable.contentHash
    var quoteStart by LiteLLMArtifactCommentTableTable.quoteStart
    var quoteEnd by LiteLLMArtifactCommentTableTable.quoteEnd
    var quote by LiteLLMArtifactCommentTableTable.quote
    var resolved by LiteLLMArtifactCommentTableTable.resolved
    var createdAt by LiteLLMArtifactCommentTableTable.createdAt
    val artifact by LiteLLMArtifactTableEntity referencedOn LiteLLMArtifactCommentTableTable.artifactId
    var author by LiteLLMUserTableEntity optionalReferencedOn LiteLLMArtifactCommentTableTable.userId
    val parent by LiteLLMArtifactCommentTableEntity optionalReferencedOn LiteLLMArtifactCommentTableTable
    val replies by LiteLLMArtifactCommentTableEntity optionalReferrersOn LiteLLMArtifactCommentTableTable
}
