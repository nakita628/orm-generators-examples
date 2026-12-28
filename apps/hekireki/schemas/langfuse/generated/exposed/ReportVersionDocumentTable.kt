package langfuse.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import org.jetbrains.exposed.v1.json.jsonb

object ReportVersionDocumentTable : CompositeIdTable("report_version_documents") {
    val reportId = text("report_id").entityId()
    val documentId = text("document_id").entityId()
    val version = integer("report_version").entityId()
    val title = text("title")
    val properties = jsonb<String>("properties", { it }, { it }).default("{}")
    val blocks = jsonb<String>("blocks", { it }, { it })

    /**
     * Tombstone: if this is the latest row at or before the requested revision,
     * omit the document rather than falling back to an older row.
     */
    val deleted = bool("deleted").default(false)
    override val primaryKey = PrimaryKey(reportId, version, documentId, name = "report_version_documents_pkey")

    init {
        index(
            "report_version_documents_report_id_document_id_report_versi_idx",
            false,
            functions =
                listOf(indexExpression("\"report_id\""), indexExpression("\"document_id\""), indexExpression("\"report_version\" DESC")),
        )
        foreignKey(
            reportId to ReportVersionTable.reportId,
            version to ReportVersionTable.version,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "report_version_documents_report_id_report_version_fkey",
        )
    }
}
