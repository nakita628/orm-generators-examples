package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * A daily insights schedule's last run that started, folded from its run events (modules/insight,
 * ADR-004): in flight until it settles, then the last run: its start and how it ended.
 */
class InsightRunInFlightProjectionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, InsightRunInFlightProjectionEntity>(InsightRunInFlightProjectionTable)

    var projectId by InsightRunInFlightProjectionTable.projectId

    /** The last run that started, its Langy conversation and when. NULL until one started. */
    var runId by InsightRunInFlightProjectionTable.runId
    var conversationId by InsightRunInFlightProjectionTable.conversationId
    var startedAt by InsightRunInFlightProjectionTable.startedAt

    /** The last run that settled, started or not, and how it ended. NULL until one did. */
    var lastSettledRunId by InsightRunInFlightProjectionTable.lastSettledRunId
    var lastRunAt by InsightRunInFlightProjectionTable.lastRunAt

    /** filed | nothing | failed | skipped */
    var lastRunOutcome by InsightRunInFlightProjectionTable.lastRunOutcome
    var lastRunReason by InsightRunInFlightProjectionTable.lastRunReason
    var lastRunFiled by InsightRunInFlightProjectionTable.lastRunFiled

    /** How many insights the run found still true and renewed. */
    var lastRunRenewed by InsightRunInFlightProjectionTable.lastRunRenewed
    var lastRunConversationId by InsightRunInFlightProjectionTable.lastRunConversationId

    /**
     * The newest run the row took, started or settled: its id, its slot and when it started
     * (NULL on a run that did not carry it). An older run's event leaves the row. NULL until one.
     */
    var newestRunId by InsightRunInFlightProjectionTable.newestRunId
    var newestRunSlot by InsightRunInFlightProjectionTable.newestRunSlot
    var newestRunSince by InsightRunInFlightProjectionTable.newestRunSince

    /**
     * The last settled run's slot and when it started (NULL on a run that did not carry it). An
     * outcome of a run older than it leaves the row. NULL until one settled.
     */
    var lastSettledRunSlot by InsightRunInFlightProjectionTable.lastSettledRunSlot
    var lastSettledRunSince by InsightRunInFlightProjectionTable.lastSettledRunSince

    /** When the last settled run's turn started. NULL on a run that never started. */
    var lastSettledRunStartedAt by InsightRunInFlightProjectionTable.lastSettledRunStartedAt

    /**
     * The run a newer run's start took the place of before it settled, and when its turn
     * started, so its own outcome still reads its start. NULL until a start took one's place.
     */
    var overtakenRunId by InsightRunInFlightProjectionTable.overtakenRunId
    var overtakenRunStartedAt by InsightRunInFlightProjectionTable.overtakenRunStartedAt
    var createdAt by InsightRunInFlightProjectionTable.createdAt
    var updatedAt by InsightRunInFlightProjectionTable.updatedAt
    var occurredAt by InsightRunInFlightProjectionTable.occurredAt
    var acceptedAt by InsightRunInFlightProjectionTable.acceptedAt
    var lastEventId by InsightRunInFlightProjectionTable.lastEventId
    var projectionVersion by InsightRunInFlightProjectionTable.projectionVersion
}
