package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable

object LiteLLMArtifactPageTableTable : IdTable<String>("\"LiteLLM_ArtifactPageTable\"") {
    override val id =
        text("artifact_id")
            .references(
                LiteLLMArtifactTableTable.id,
                onDelete = ReferenceOption.CASCADE,
                onUpdate = ReferenceOption.CASCADE,
                fkName = "\"LiteLLM_ArtifactPageTable_artifact_id_fkey\"",
            ).entityId()
    val content = text("html")
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_ArtifactPageTable_pkey\"")
}
