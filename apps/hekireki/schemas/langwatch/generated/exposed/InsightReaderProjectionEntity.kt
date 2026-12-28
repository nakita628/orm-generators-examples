package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One reader's own state on one insight (seen, done, kept, postponed, acted), folded from the
 * same stream: a personal insight's owner, or each member reading a team insight.
 */
class InsightReaderProjectionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, InsightReaderProjectionEntity>(InsightReaderProjectionTable)

    var projectId by InsightReaderProjectionTable.projectId
    var insightId by InsightReaderProjectionTable.insightId
    var userId by InsightReaderProjectionTable.userId
    var seenAt by InsightReaderProjectionTable.seenAt
    var archivedAt by InsightReaderProjectionTable.archivedAt
    var keptAt by InsightReaderProjectionTable.keptAt

    /** Out of the reader's Inbox until then; NULL when not postponed. */
    var postponedUntil by InsightReaderProjectionTable.postponedUntil

    /** When they postponed it; NULL when not postponed. */
    var postponedAt by InsightReaderProjectionTable.postponedAt

    /**
     * Their last press or comment on the card: when, action | comment, and the action a
     * press named (NULL for a comment). NULL until they made one.
     */
    var actedAt by InsightReaderProjectionTable.actedAt
    var actionKind by InsightReaderProjectionTable.actionKind
    var actionId by InsightReaderProjectionTable.actionId
    var createdAt by InsightReaderProjectionTable.createdAt
    var updatedAt by InsightReaderProjectionTable.updatedAt
    var occurredAt by InsightReaderProjectionTable.occurredAt
    var acceptedAt by InsightReaderProjectionTable.acceptedAt
    var lastEventId by InsightReaderProjectionTable.lastEventId
    var projectionVersion by InsightReaderProjectionTable.projectionVersion
}
