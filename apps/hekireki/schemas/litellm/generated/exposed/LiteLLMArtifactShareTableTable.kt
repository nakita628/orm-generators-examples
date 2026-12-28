package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable

object LiteLLMArtifactShareTableTable : CompositeIdTable("\"LiteLLM_ArtifactShareTable\"") {
    val artifactId =
        reference(
            "artifact_id",
            LiteLLMArtifactTableTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ArtifactShareTable_artifact_id_fkey\"",
        )
    val userId =
        reference(
            "user_id",
            LiteLLMUserTableTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ArtifactShareTable_user_id_fkey\"",
        )
    override val primaryKey = PrimaryKey(artifactId, userId, name = "\"LiteLLM_ArtifactShareTable_pkey\"")

    init {
        addIdColumn(artifactId)
        addIdColumn(userId)
        index("\"LiteLLM_ArtifactShareTable_user_id_idx\"", false, userId)
    }
}
