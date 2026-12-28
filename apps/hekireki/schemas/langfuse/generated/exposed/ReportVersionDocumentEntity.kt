package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class ReportVersionDocumentEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<ReportVersionDocumentEntity>(ReportVersionDocumentTable)

    val reportId by ReportVersionDocumentTable.reportId
    val documentId by ReportVersionDocumentTable.documentId
    val version by ReportVersionDocumentTable.version
    val reportVersion by ReportVersionEntity referencedOn ReportVersionDocumentTable
    var title by ReportVersionDocumentTable.title
    var properties by ReportVersionDocumentTable.properties
    var blocks by ReportVersionDocumentTable.blocks

    /**
     * Tombstone: if this is the latest row at or before the requested revision,
     * omit the document rather than falling back to an older row.
     */
    var deleted by ReportVersionDocumentTable.deleted
}
