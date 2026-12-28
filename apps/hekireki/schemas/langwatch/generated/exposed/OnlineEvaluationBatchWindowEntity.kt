package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One window of a batch-level online evaluation: what it matched and sent, and how it ended
 * (ADR-261). The window's end identifies it; a row is claimed before the window runs.
 */
class OnlineEvaluationBatchWindowEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, OnlineEvaluationBatchWindowEntity>(OnlineEvaluationBatchWindowTable)

    var projectId by OnlineEvaluationBatchWindowTable.projectId
    var monitorId by OnlineEvaluationBatchWindowTable.monitorId
    var periodStart by OnlineEvaluationBatchWindowTable.periodStart
    var periodEnd by OnlineEvaluationBatchWindowTable.periodEnd

    /** running, judged, capped, limited, failed or crashed */
    var status by OnlineEvaluationBatchWindowTable.status
    var matched by OnlineEvaluationBatchWindowTable.matched
    var sent by OnlineEvaluationBatchWindowTable.sent
    var error by OnlineEvaluationBatchWindowTable.error
    var startedAt by OnlineEvaluationBatchWindowTable.startedAt
    var finishedAt by OnlineEvaluationBatchWindowTable.finishedAt

    /** When the batch clock recorded that the window's results settled (ADR-263) */
    var reportedAt by OnlineEvaluationBatchWindowTable.reportedAt

    /** Its late traces are judged up to this time (ADR-261); null on an older release's window */
    var lateReadAt by OnlineEvaluationBatchWindowTable.lateReadAt

    /** The late traces, or their conversations, that matched and sent already count (ADR-261) */
    var lateItems by OnlineEvaluationBatchWindowTable.lateItems

    /** The last trace a full read of its late traces reached, and when the read began (ADR-261) */
    var lateAfterTraceId by OnlineEvaluationBatchWindowTable.lateAfterTraceId
    var lateSinceAt by OnlineEvaluationBatchWindowTable.lateSinceAt

    /** Whether its items are conversations; null on an older release's window: traces */
    var byConversation by OnlineEvaluationBatchWindowTable.byConversation
}
