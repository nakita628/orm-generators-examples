package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * A daily insights schedule's last run that started, folded from its run events (modules/insight,
 * ADR-004): in flight until it settles, then the last run: its start and how it ended.
 */
object InsightRunInFlightProjectionTable : IdTable<String>("\"InsightRunInFlightProjection\"") {
    /** The schedule id, which is also its aggregate id. */
    override val id = text("id").entityId()
    val projectId = text("projectId")

    /** The last run that started, its Langy conversation and when. NULL until one started. */
    val runId = text("runId").nullable()
    val conversationId = text("conversationId").nullable()
    val startedAt = double("startedAt").nullable()

    /** The last run that settled, started or not, and how it ended. NULL until one did. */
    val lastSettledRunId = text("lastSettledRunId").nullable()
    val lastRunAt = double("lastRunAt").nullable()

    /** filed | nothing | failed | skipped */
    val lastRunOutcome = text("lastRunOutcome").nullable()
    val lastRunReason = text("lastRunReason").nullable()
    val lastRunFiled = integer("lastRunFiled").nullable()

    /** How many insights the run found still true and renewed. */
    val lastRunRenewed = integer("lastRunRenewed").nullable()
    val lastRunConversationId = text("lastRunConversationId").nullable()

    /**
     * The newest run the row took, started or settled: its id, its slot and when it started
     * (NULL on a run that did not carry it). An older run's event leaves the row. NULL until one.
     */
    val newestRunId = text("newestRunId").nullable()
    val newestRunSlot = double("newestRunSlot").nullable()
    val newestRunSince = double("newestRunSince").nullable()

    /**
     * The last settled run's slot and when it started (NULL on a run that did not carry it). An
     * outcome of a run older than it leaves the row. NULL until one settled.
     */
    val lastSettledRunSlot = double("lastSettledRunSlot").nullable()
    val lastSettledRunSince = double("lastSettledRunSince").nullable()

    /** When the last settled run's turn started. NULL on a run that never started. */
    val lastSettledRunStartedAt = double("lastSettledRunStartedAt").nullable()

    /**
     * The run a newer run's start took the place of before it settled, and when its turn
     * started, so its own outcome still reads its start. NULL until a start took one's place.
     */
    val overtakenRunId = text("overtakenRunId").nullable()
    val overtakenRunStartedAt = double("overtakenRunStartedAt").nullable()
    val createdAt = double("createdAt")
    val updatedAt = double("updatedAt")
    val occurredAt = double("occurredAt")
    val acceptedAt = double("acceptedAt")
    val lastEventId = text("lastEventId")
    val projectionVersion = text("projectionVersion")
    override val primaryKey = PrimaryKey(id, name = "\"InsightRunInFlightProjection_pkey\"")
}
