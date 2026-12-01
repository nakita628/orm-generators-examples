package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One value of one Member attribute for one membership. A member holds several values for a key as
 * several rows ("Sweden", "Norway"). Deleted with the membership or the key.
 *
 * @property value - Stored as entered (trimmed). Matching ignores case and surrounding spaces.
 * @property normalizedValue - `lower(trim(value))`, unique per member and key, so "sweden" next to
 * "Sweden" is one value
 */
object MemberAttributeValueTable : IdTable<String>("\"MemberAttributeValue\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val attributeKeyId =
        reference(
            "attributeKeyId",
            MemberAttributeKeyTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"MemberAttributeValue_attributeKeyId_fkey\"",
        )
    val userId = text("userId")
    val organizationId = text("organizationId")
    val value = text("value")
    val normalizedValue = text("normalizedValue")
    override val primaryKey = PrimaryKey(id, name = "\"MemberAttributeValue_pkey\"")

    init {
        index("\"MemberAttributeValue_userId_organizationId_idx\"", false, userId, organizationId)
        index("\"MemberAttributeValue_attributeKeyId_normalizedValue_idx\"", false, attributeKeyId, normalizedValue)
        uniqueIndex("MemberAttributeValue_attributeKeyId_userId_normalizedValue_key", attributeKeyId, userId, normalizedValue)
        foreignKey(
            userId to MembershipTable.userId,
            organizationId to MembershipTable.organizationId,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"MemberAttributeValue_userId_organizationId_fkey\"",
        )
    }
}
