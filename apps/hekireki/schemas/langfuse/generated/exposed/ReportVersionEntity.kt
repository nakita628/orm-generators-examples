package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class ReportVersionEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<ReportVersionEntity>(ReportVersionTable)

    val reportId by ReportVersionTable.reportId
    val report by ReportEntity referencedOn ReportVersionTable.reportId
    val version by ReportVersionTable.version
    var authorId by ReportVersionTable.authorId
    var editedAt by ReportVersionTable.editedAt
    var layout by ReportVersionTable.layout
    val documents by ReportVersionDocumentEntity referrersOn ReportVersionDocumentTable
}
