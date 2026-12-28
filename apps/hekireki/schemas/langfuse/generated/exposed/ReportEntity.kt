package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class ReportEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ReportEntity>(ReportTable)

    var projectId by ReportTable.projectId
    var project by ProjectEntity referencedOn ReportTable.projectId
    var ownerId by ReportTable.ownerId
    var owner by UserEntity optionalReferencedOn ReportTable.ownerId
    var visibility by ReportTable.visibility
    var title by ReportTable.title
    var createdAt by ReportTable.createdAt
    var updatedAt by ReportTable.updatedAt
    val versions by ReportVersionEntity referrersOn ReportVersionTable.reportId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ReportTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
