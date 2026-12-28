package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One person's verdict on one stored output of an experiment. Plain ids, no relations. */
object ExperimentResultFeedbackTable : IdTable<String>("\"ExperimentResultFeedback\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val experimentId = text("experimentId")

    /** "v1:" + sha256 of the output judged; see experiment-result-feedback-key.rules.ts */
    val resultKey = text("resultKey")

    /** The run it was last given in; information only, not part of the identity. */
    val runId = text("runId")

    /** The run's row, not the board's. */
    val rowIndex = integer("rowIndex")
    val targetId = text("targetId")
    val traceId = text("traceId").nullable()

    /** Null once the author is erased. */
    val userId = text("userId").nullable()

    /** "up" or "down", checked by Zod at the boundary. */
    val verdict = text("verdict")
    val comment = text("comment").nullable()

    /** A short free-text label the author put on the output; checked for length by Zod. */
    val category = text("category").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"ExperimentResultFeedback_pkey\"")

    init {
        index("\"ExperimentResultFeedback_projectId_traceId_idx\"", false, projectId, traceId)
        index("\"ExperimentResultFeedback_userId_idx\"", false, userId)
        uniqueIndex("\"ExperimentResultFeedback_result_author_key\"", projectId, experimentId, resultKey, userId)
    }
}
