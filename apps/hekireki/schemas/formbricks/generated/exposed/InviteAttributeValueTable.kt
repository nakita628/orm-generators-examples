package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Member attribute values an invite carries. Copied onto the membership when the person accepts. */
object InviteAttributeValueTable : IdTable<String>("\"InviteAttributeValue\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val inviteId =
        reference(
            "inviteId",
            InviteTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"InviteAttributeValue_inviteId_fkey\"",
        )
    val attributeKeyId =
        reference(
            "attributeKeyId",
            MemberAttributeKeyTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"InviteAttributeValue_attributeKeyId_fkey\"",
        )
    val value = text("value")
    val normalizedValue = text("normalizedValue")
    override val primaryKey = PrimaryKey(id, name = "\"InviteAttributeValue_pkey\"")

    init {
        index("\"InviteAttributeValue_attributeKeyId_idx\"", false, attributeKeyId)
        uniqueIndex("InviteAttributeValue_inviteId_attributeKeyId_normalizedValu_key", inviteId, attributeKeyId, normalizedValue)
    }
}
