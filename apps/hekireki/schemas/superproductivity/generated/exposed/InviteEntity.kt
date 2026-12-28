package superproductivity.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * Sign-up link the owner of a server without SMTP creates; see
 * src/private-install/private-install.store.ts. Redeeming deletes the row.
 */
class InviteEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, InviteEntity>(InviteTable)

    var tokenHash by InviteTable.tokenHash
    var createdBy by InviteTable.createdBy
    var createdAt by InviteTable.createdAt
    var expiresAt by InviteTable.expiresAt
    var user by UserEntity referencedOn InviteTable.createdBy
}
