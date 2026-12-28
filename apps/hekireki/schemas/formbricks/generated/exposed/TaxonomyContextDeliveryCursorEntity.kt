package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** One instance-level cursor bounds repair scans; it carries no context or answer content. */
class TaxonomyContextDeliveryCursorEntity(
    id: EntityID<Int>,
) : Entity<Int>(id) {
    companion object : EntityClass<Int, TaxonomyContextDeliveryCursorEntity>(TaxonomyContextDeliveryCursorTable)

    var lastDatasetId by TaxonomyContextDeliveryCursorTable.lastDatasetId
}
