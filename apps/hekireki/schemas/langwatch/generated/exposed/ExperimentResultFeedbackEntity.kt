package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One person's verdict on one stored output of an experiment. Plain ids, no relations. */
class ExperimentResultFeedbackEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ExperimentResultFeedbackEntity>(ExperimentResultFeedbackTable)

    var projectId by ExperimentResultFeedbackTable.projectId
    var experimentId by ExperimentResultFeedbackTable.experimentId

    /** "v1:" + sha256 of the output judged; see experiment-result-feedback-key.rules.ts */
    var resultKey by ExperimentResultFeedbackTable.resultKey

    /** The run it was last given in; information only, not part of the identity. */
    var runId by ExperimentResultFeedbackTable.runId

    /** The run's row, not the board's. */
    var rowIndex by ExperimentResultFeedbackTable.rowIndex
    var targetId by ExperimentResultFeedbackTable.targetId
    var traceId by ExperimentResultFeedbackTable.traceId

    /** Null once the author is erased. */
    var userId by ExperimentResultFeedbackTable.userId

    /** "up" or "down", checked by Zod at the boundary. */
    var verdict by ExperimentResultFeedbackTable.verdict
    var comment by ExperimentResultFeedbackTable.comment

    /** A short free-text label the author put on the output; checked for length by Zod. */
    var category by ExperimentResultFeedbackTable.category
    var createdAt by ExperimentResultFeedbackTable.createdAt
    var updatedAt by ExperimentResultFeedbackTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ExperimentResultFeedbackTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
