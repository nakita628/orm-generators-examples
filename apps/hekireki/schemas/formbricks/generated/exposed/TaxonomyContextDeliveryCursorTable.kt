package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/** One instance-level cursor bounds repair scans; it carries no context or answer content. */
object TaxonomyContextDeliveryCursorTable : IdTable<Int>("\"TaxonomyContextDeliveryCursor\"") {
    override val id = integer("id").default(1).entityId()
    val lastDatasetId = text("lastDatasetId").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"TaxonomyContextDeliveryCursor_pkey\"")
}
