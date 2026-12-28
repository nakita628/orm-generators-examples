package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable

object HaloAutomationTriggerTable : IdTable<String>("halo_automation_triggers") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val automationId =
        reference(
            "automation_id",
            HaloAutomationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "halo_automation_triggers_automation_id_fkey",
        )
    val type = pgEnum("type", "\"HaloAutomationTriggerType\"", HaloAutomationTriggerType.entries, HaloAutomationTriggerType::dbName)
    val position = integer("position")
    val cron = text("cron")
    val timeZone = text("time_zone")
    override val primaryKey = PrimaryKey(id, name = "halo_automation_triggers_pkey")

    init {
        uniqueIndex("halo_automation_triggers_automation_id_type_position_key", automationId, type, position)
    }
}
