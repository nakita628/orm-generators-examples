package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A Member attribute key (ENG-7468): one entry of an organization-wide list that Owners and Managers
 * define, such as Country. Dashboard Viewer access matches a Feedback Record field against a viewer's
 * values for a key. The built-in Email attribute is never stored: it is read from the login email.
 *
 * @property key - The identifier used in Dashboard Viewer access and CSV columns. Never changes.
 * @property label - The name shown as a column and field label
 */
object MemberAttributeKeyTable : IdTable<String>("\"MemberAttributeKey\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"MemberAttributeKey_organizationId_fkey\"",
        )
    val key = text("key")
    val label = text("label")
    val description = text("description").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"MemberAttributeKey_pkey\"")

    init {
        index("\"MemberAttributeKey_organizationId_created_at_idx\"", false, organizationId, createdAt)
        uniqueIndex("\"MemberAttributeKey_organizationId_key_key\"", organizationId, key)
    }
}
