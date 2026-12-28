package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Organization-owned business context. A revision is a complete snapshot, never a partial import. */
class KnowledgeGraphEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, KnowledgeGraphEntity>(KnowledgeGraphTable)

    var createdAt by KnowledgeGraphTable.createdAt
    var updatedAt by KnowledgeGraphTable.updatedAt
    var organizationId by KnowledgeGraphTable.organizationId
    var organization by OrganizationEntity referencedOn KnowledgeGraphTable.organizationId
    var name by KnowledgeGraphTable.name
    var revision by KnowledgeGraphTable.revision
    var document by KnowledgeGraphTable.document
    var isDefault by KnowledgeGraphTable.isDefault
    var creationKey by KnowledgeGraphTable.creationKey
    var creationHash by KnowledgeGraphTable.creationHash
    var archivedAt by KnowledgeGraphTable.archivedAt
    val revisions by KnowledgeGraphRevisionEntity referrersOn KnowledgeGraphRevisionTable.graphId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(KnowledgeGraphTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
