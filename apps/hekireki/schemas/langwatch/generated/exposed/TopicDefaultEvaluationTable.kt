package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * The online evaluation a project's topics are read from (at most one per project), and the move
 * from the daily topic clustering that created it: where its backfill got to and when it finished.
 */
object TopicDefaultEvaluationTable : IdTable<String>("\"TopicDefaultEvaluation\"") {
    override val id = text("projectId").entityId()
    val evaluatorId = text("evaluatorId")

    /** The move's derived online evaluation id, written with the row; null once the move finished without one. */
    val monitorId = text("monitorId").nullable()

    /** Whether the move created its online evaluation; it creates it only while this is false. */
    val monitorCreated = bool("monitorCreated").default(false)

    /**
     * The backfill's window and last sent trace, `<since>..<before>|<ts>:<traceId>`; saved as
     * `<since>..<before>|` when the evaluation is marked created, before the first page.
     */
    val backfillAfter = text("backfillAfter").nullable()
    val movedAt = pgTimestamp("movedAt", 3).nullable()

    /** Bumped by every write; a write lands only on the version its pass last read (ADR-266). */
    val version = integer("version").default(0)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"TopicDefaultEvaluation_pkey\"")
}
