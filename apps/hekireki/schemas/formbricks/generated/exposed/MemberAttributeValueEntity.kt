package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One value of one Member attribute for one membership. A member holds several values for a key as
 * several rows ("Sweden", "Norway"). Deleted with the membership or the key.
 *
 * @property value - Stored as entered (trimmed). Matching ignores case and surrounding spaces.
 * @property normalizedValue - `lower(trim(value))`, unique per member and key, so "sweden" next to
 * "Sweden" is one value
 */
class MemberAttributeValueEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, MemberAttributeValueEntity>(MemberAttributeValueTable)

    var createdAt by MemberAttributeValueTable.createdAt
    var attributeKey by MemberAttributeKeyEntity referencedOn MemberAttributeValueTable.attributeKeyId
    var attributeKeyId by MemberAttributeValueTable.attributeKeyId
    var membership by MembershipEntity referencedOn MemberAttributeValueTable
    var userId by MemberAttributeValueTable.userId
    var organizationId by MemberAttributeValueTable.organizationId
    var value by MemberAttributeValueTable.value
    var normalizedValue by MemberAttributeValueTable.normalizedValue
}
