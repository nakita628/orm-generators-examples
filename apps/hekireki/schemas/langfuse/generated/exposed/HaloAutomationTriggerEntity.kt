package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class HaloAutomationTriggerEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, HaloAutomationTriggerEntity>(HaloAutomationTriggerTable)

    var automationId by HaloAutomationTriggerTable.automationId
    var automation by HaloAutomationEntity referencedOn HaloAutomationTriggerTable.automationId
    var type by HaloAutomationTriggerTable.type
    var position by HaloAutomationTriggerTable.position
    var cron by HaloAutomationTriggerTable.cron
    var timeZone by HaloAutomationTriggerTable.timeZone
}
