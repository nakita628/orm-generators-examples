package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * One reader's own state on one insight (seen, done, kept, postponed, acted), folded from the
 * same stream: a personal insight's owner, or each member reading a team insight.
 */
object InsightReaderProjectionTable : IdTable<String>("\"InsightReaderProjection\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val insightId = text("insightId")
    val userId = text("userId")
    val seenAt = double("seenAt").nullable()
    val archivedAt = double("archivedAt").nullable()
    val keptAt = double("keptAt").nullable()

    /** Out of the reader's Inbox until then; NULL when not postponed. */
    val postponedUntil = double("postponedUntil").nullable()

    /** When they postponed it; NULL when not postponed. */
    val postponedAt = double("postponedAt").nullable()

    /**
     * Their last press or comment on the card: when, action | comment, and the action a
     * press named (NULL for a comment). NULL until they made one.
     */
    val actedAt = double("actedAt").nullable()
    val actionKind = text("actionKind").nullable()
    val actionId = text("actionId").nullable()
    val createdAt = double("createdAt")
    val updatedAt = double("updatedAt")
    val occurredAt = double("occurredAt")
    val acceptedAt = double("acceptedAt")
    val lastEventId = text("lastEventId")
    val projectionVersion = text("projectionVersion")
    override val primaryKey = PrimaryKey(id, name = "\"InsightReaderProjection_pkey\"")

    init {
        index("\"InsightReaderProjection_projectId_userId_idx\"", false, projectId, userId)
        uniqueIndex("\"InsightReaderProjection_projectId_insightId_userId_key\"", projectId, insightId, userId)
    }
}
