package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Immutable context versions, including the initial empty graph. Written in the graph transaction. */
object KnowledgeGraphRevisionTable : CompositeIdTable("\"KnowledgeGraphRevision\"") {
    val graphId =
        reference(
            "graphId",
            KnowledgeGraphTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"KnowledgeGraphRevision_graphId_fkey\"",
        )
    val revision = integer("revision").entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val document = jsonb<String>("document", { it }, { it })
    override val primaryKey = PrimaryKey(graphId, revision, name = "\"KnowledgeGraphRevision_pkey\"")

    init {
        addIdColumn(graphId)
    }
}
