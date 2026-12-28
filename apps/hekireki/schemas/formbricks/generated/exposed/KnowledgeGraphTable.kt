package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Organization-owned business context. A revision is a complete snapshot, never a partial import. */
object KnowledgeGraphTable : IdTable<String>("\"KnowledgeGraph\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"KnowledgeGraph_organizationId_fkey\"",
        )
    val name = text("name")
    val revision = integer("revision").default(1)
    val document = jsonb<String>("document", { it }, { it }).default("{\"schemaVersion\":1,\"sections\":[]}")
    val isDefault = bool("isDefault").default(false)
    val creationKey = text("creationKey").nullable()
    val creationHash = text("creationHash").nullable()
    val archivedAt = pgTimestamp("archivedAt", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "\"KnowledgeGraph_pkey\"")

    init {
        index("\"KnowledgeGraph_organizationId_archivedAt_idx\"", false, organizationId, archivedAt)
        uniqueIndex("\"KnowledgeGraph_id_organizationId_key\"", id, organizationId)
        uniqueIndex("\"KnowledgeGraph_organizationId_name_key\"", organizationId, name)
        uniqueIndex("\"KnowledgeGraph_organizationId_creationKey_key\"", organizationId, creationKey)
    }
}
