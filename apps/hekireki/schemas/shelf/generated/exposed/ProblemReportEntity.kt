package shelf.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class ProblemReportEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ProblemReportEntity>(ProblemReportTable)

    var content by ProblemReportTable.content
    var createdAt by ProblemReportTable.createdAt
    var updatedAt by ProblemReportTable.updatedAt
    var asset by AssetEntity referencedOn ProblemReportTable.assetId
    var assetId by ProblemReportTable.assetId
    var organization by OrganizationEntity referencedOn ProblemReportTable.organizationId
    var organizationId by ProblemReportTable.organizationId
    var reporter by UserEntity optionalReferencedOn ProblemReportTable.reporterId
    var reporterId by ProblemReportTable.reporterId
    var resolvedAt by ProblemReportTable.resolvedAt
    var resolvedBy by UserEntity optionalReferencedOn ProblemReportTable.resolvedById
    var resolvedById by ProblemReportTable.resolvedById
    var note by NoteEntity referencedOn ProblemReportTable.noteId
    var noteId by ProblemReportTable.noteId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ProblemReportTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
