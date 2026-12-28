package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One immutable snapshot of an evaluator; the Evaluator row is always the latest. */
object EvaluatorVersionTable : IdTable<String>("\"EvaluatorVersion\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val evaluatorId = text("evaluatorId")
    val version = integer("version")
    val name = text("name")
    val type = text("type")
    val config = jsonb<String>("config", { it }, { it })

    /** The engine this version snapshots (ADR-234); null for versions written before it. */
    val engine = jsonb<String>("engine", { it }, { it }).nullable()
    val workflowId = text("workflowId").nullable()

    /** The workflow version this version runs; null runs the published one. */
    val workflowVersionId = text("workflowVersionId").nullable()
    val commitMessage = text("commitMessage").nullable()
    val authorId = text("authorId").nullable()

    /** "user", "api_key" or "system": who wrote the version when authorId is null. */
    val authorKind = text("authorKind").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"EvaluatorVersion_pkey\"")

    init {
        index("\"EvaluatorVersion_projectId_idx\"", false, projectId)
        uniqueIndex("\"EvaluatorVersion_evaluatorId_version_key\"", evaluatorId, version)
    }
}
