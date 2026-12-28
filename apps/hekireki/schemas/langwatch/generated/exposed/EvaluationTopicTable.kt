package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A topic an online evaluation's topic clustering found (ADR-262): its name, and the centroid and
 * p95 distance later windows assign by. Kept apart from `Topic`, which the daily clustering owns.
 */
object EvaluationTopicTable : IdTable<String>("\"EvaluationTopic\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val monitorId = text("monitorId")
    val name = text("name")
    val centroid = jsonb<String>("centroid", { it }, { it })
    val p95Distance = double("p95Distance")
    val embeddingsModel = text("embeddingsModel")
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"EvaluationTopic_pkey\"")

    init {
        index("\"EvaluationTopic_projectId_monitorId_idx\"", false, projectId, monitorId)
    }
}
