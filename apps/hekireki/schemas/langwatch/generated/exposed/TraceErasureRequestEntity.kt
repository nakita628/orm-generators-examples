package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * The `trace_erasure` aggregate's Postgres projection (ADR-217): one GDPR erasure request, who
 * asked, for whom, which projects and how far each owner got, folded from the request's events.
 * It holds no trace content.
 */
class TraceErasureRequestEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, TraceErasureRequestEntity>(TraceErasureRequestTable)

    var organizationId by TraceErasureRequestTable.organizationId
    var requestedByUserId by TraceErasureRequestTable.requestedByUserId
    var reference by TraceErasureRequestTable.reference
    var subjectKind by TraceErasureRequestTable.subjectKind
    var subjectUserId by TraceErasureRequestTable.subjectUserId
    var source by TraceErasureRequestTable.source1
    var projectIds by TraceErasureRequestTable.projectIds
    var traceCount by TraceErasureRequestTable.traceCount
    var erasedTraceCount by TraceErasureRequestTable.erasedTraceCount
    var status by TraceErasureRequestTable.status
    var progress by TraceErasureRequestTable.progress
    var timeline by TraceErasureRequestTable.timeline
    var requestedAt by TraceErasureRequestTable.requestedAt
    var erasingStartedAt by TraceErasureRequestTable.erasingStartedAt
    var finishedAt by TraceErasureRequestTable.finishedAt
    var lastAppliedEventId by TraceErasureRequestTable.lastAppliedEventId
    var lastAcceptedAt by TraceErasureRequestTable.lastAcceptedAt
    var lastOccurredAt by TraceErasureRequestTable.lastOccurredAt
    var projectionVersion by TraceErasureRequestTable.projectionVersion
    var createdAt by TraceErasureRequestTable.createdAt
    var updatedAt by TraceErasureRequestTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(TraceErasureRequestTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
