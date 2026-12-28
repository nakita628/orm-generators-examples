package langfuse.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import org.jetbrains.exposed.v1.json.jsonb

object ReportVersionTable : CompositeIdTable("report_versions") {
    val reportId =
        reference(
            "report_id",
            ReportTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "report_versions_report_id_fkey",
        )
    val version = integer("version").entityId()
    val authorId = text("author_id").nullable()
    val editedAt = pgTimestamp("edited_at", 3).nullable()
    val layout = jsonb<String>("layout", { it }, { it }).default("{\"kind\":\"default\"}")
    override val primaryKey = PrimaryKey(reportId, version, name = "report_versions_pkey")

    init {
        addIdColumn(reportId)
    }
}
