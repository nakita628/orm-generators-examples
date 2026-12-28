package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class LiteLLMArtifactTableEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, LiteLLMArtifactTableEntity>(LiteLLMArtifactTableTable)

    var userId by LiteLLMArtifactTableTable.userId
    var teamId by LiteLLMArtifactTableTable.teamId
    var title by LiteLLMArtifactTableTable.title
    var visibility by LiteLLMArtifactTableTable.visibility
    var format by LiteLLMArtifactTableTable.format
    var storageUrl by LiteLLMArtifactTableTable.storageUrl
    var createdAt by LiteLLMArtifactTableTable.createdAt
    var updatedAt by LiteLLMArtifactTableTable.updatedAt
    var owner by LiteLLMUserTableEntity referencedOn LiteLLMArtifactTableTable.userId
    var team by LiteLLMTeamTableEntity optionalReferencedOn LiteLLMArtifactTableTable.teamId
    val shares by LiteLLMArtifactShareTableEntity referrersOn LiteLLMArtifactShareTableTable.artifactId
    val pages by LiteLLMArtifactPageTableEntity referrersOn LiteLLMArtifactPageTableTable.id
    val comments by LiteLLMArtifactCommentTableEntity referrersOn LiteLLMArtifactCommentTableTable.artifactId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(LiteLLMArtifactTableTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
