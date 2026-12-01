package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** Member attribute values an invite carries. Copied onto the membership when the person accepts. */
class InviteAttributeValueEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, InviteAttributeValueEntity>(InviteAttributeValueTable)

    var createdAt by InviteAttributeValueTable.createdAt
    var invite by InviteEntity referencedOn InviteAttributeValueTable.inviteId
    var inviteId by InviteAttributeValueTable.inviteId
    var attributeKey by MemberAttributeKeyEntity referencedOn InviteAttributeValueTable.attributeKeyId
    var attributeKeyId by InviteAttributeValueTable.attributeKeyId
    var value by InviteAttributeValueTable.value
    var normalizedValue by InviteAttributeValueTable.normalizedValue
}
