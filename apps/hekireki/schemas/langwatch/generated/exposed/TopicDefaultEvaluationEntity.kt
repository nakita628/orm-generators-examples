package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * The online evaluation a project's topics are read from (at most one per project), and the move
 * from the daily topic clustering that created it: where its backfill got to and when it finished.
 */
class TopicDefaultEvaluationEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, TopicDefaultEvaluationEntity>(TopicDefaultEvaluationTable)

    var evaluatorId by TopicDefaultEvaluationTable.evaluatorId

    /** The move's derived online evaluation id, written with the row; null once the move finished without one. */
    var monitorId by TopicDefaultEvaluationTable.monitorId

    /** Whether the move created its online evaluation; it creates it only while this is false. */
    var monitorCreated by TopicDefaultEvaluationTable.monitorCreated

    /**
     * The backfill's window and last sent trace, `<since>..<before>|<ts>:<traceId>`; saved as
     * `<since>..<before>|` when the evaluation is marked created, before the first page.
     */
    var backfillAfter by TopicDefaultEvaluationTable.backfillAfter
    var movedAt by TopicDefaultEvaluationTable.movedAt

    /** Bumped by every write; a write lands only on the version its pass last read (ADR-266). */
    var version by TopicDefaultEvaluationTable.version
    var createdAt by TopicDefaultEvaluationTable.createdAt
    var updatedAt by TopicDefaultEvaluationTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(TopicDefaultEvaluationTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
