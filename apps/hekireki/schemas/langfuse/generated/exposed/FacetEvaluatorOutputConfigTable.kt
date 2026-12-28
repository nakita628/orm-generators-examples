package langfuse.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

object FacetEvaluatorOutputConfigTable : IdTable<String>("facet_evaluator_output_configs") {
    override val id =
        text("evaluator_id")
            .references(
                EvaluatorTable.id,
                onDelete = ReferenceOption.CASCADE,
                onUpdate = ReferenceOption.CASCADE,
                fkName = "facet_evaluator_output_configs_evaluator_id_fkey",
            ).entityId()
    val projectId =
        reference(
            "project_id",
            ProjectTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "facet_evaluator_output_configs_project_id_fkey",
        )
    val clustering = jsonb<String>("clustering", { it }, { it }).default("{}")
    val display = jsonb<String>("display", { it }, { it }).default("{}")
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "facet_evaluator_output_configs_pkey")

    init {
        index("facet_evaluator_output_configs_project_id_idx", false, projectId)
    }
}
