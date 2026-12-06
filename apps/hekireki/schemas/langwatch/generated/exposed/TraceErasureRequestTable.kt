package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * The `trace_erasure` aggregate's Postgres projection (ADR-217): one GDPR erasure request, who
 * asked, for whom, which projects and how far each owner got, folded from the request's events.
 * It holds no trace content.
 */
object TraceErasureRequestTable : IdTable<String>("\"TraceErasureRequest\"") {
    override val id = text("id").entityId()
    val organizationId = text("organizationId")
    val requestedByUserId = text("requestedByUserId")
    val reference = text("reference").nullable()
    val subjectKind = text("subjectKind")
    val subjectUserId = text("subjectUserId").nullable()
    val source1 = text("source")
    val projectIds = array("projectIds", TextColumnType()).nullable()
    val traceCount = integer("traceCount")
    val erasedTraceCount = integer("erasedTraceCount").default(0)
    val status = text("status")
    val progress = jsonb<String>("progress", { it }, { it })
    val timeline = jsonb<String>("timeline", { it }, { it })
    val requestedAt = pgTimestamp("requestedAt", 3)
    val erasingStartedAt = pgTimestamp("erasingStartedAt", 3).nullable()
    val finishedAt = pgTimestamp("finishedAt", 3).nullable()
    val lastAppliedEventId = text("lastAppliedEventId")
    val lastAcceptedAt = long("lastAcceptedAt")
    val lastOccurredAt = long("lastOccurredAt")
    val projectionVersion = text("projectionVersion")
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"TraceErasureRequest_pkey\"")

    init {
        index("\"TraceErasureRequest_organizationId_requestedAt_idx\"", false, organizationId, requestedAt)
    }
}
