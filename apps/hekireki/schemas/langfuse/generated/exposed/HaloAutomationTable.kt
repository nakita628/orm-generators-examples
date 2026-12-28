package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object HaloAutomationTable : IdTable<String>("halo_automations") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val projectId =
        reference(
            "project_id",
            ProjectTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "halo_automations_project_id_fkey",
        )
    val createdByUserId =
        optReference(
            "created_by_user_id",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "halo_automations_created_by_user_id_fkey",
        )
    val name = text("name")
    val instruction = text("instruction")
    val scheduleCursor = pgTimestamp("schedule_cursor", 3)
    val pausedAt = pgTimestamp("paused_at", 3).nullable()
    val deletedAt = pgTimestamp("deleted_at", 3).nullable()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "halo_automations_pkey")

    init {
        index("halo_automations_project_id_created_by_user_id_deleted_at_idx", false, projectId, createdByUserId, deletedAt)
    }
}
