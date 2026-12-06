package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object GroupTable : IdTable<String>("groups") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val orgId =
        reference(
            "org_id",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "groups_org_id_fkey",
        )
    val displayName = text("display_name")
    val externalId = text("external_id").nullable()
    val source1 = pgEnum("source", "\"GroupSource\"", GroupSource.entries, GroupSource::dbName)
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "groups_pkey")

    init {
        index("groups_org_id_display_name_idx", false, orgId, displayName)
    }
}
