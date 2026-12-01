package postiz.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class AutomationEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, AutomationEntity>(AutomationTable)

    var organizationId by AutomationTable.organizationId
    var name by AutomationTable.name
    var platform by AutomationTable.platform
    var data by AutomationTable.data
    var channels by AutomationTable.channels
    var activated by AutomationTable.activated
    var createdAt by AutomationTable.createdAt
    var updatedAt by AutomationTable.updatedAt
    var deletedAt by AutomationTable.deletedAt
    var organization by OrganizationEntity referencedOn AutomationTable.organizationId
    val runs by AutomationRunEntity referrersOn AutomationRunTable.automationId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(AutomationTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
