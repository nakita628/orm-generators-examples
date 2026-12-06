package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * A second factor a user signs in with. Kept off the User row because UserService caches whole
 * users in Redis, and secrets must not be copied there. One row per factor, so passkeys can be
 * added later as another type with their own columns.
 */
class MfaFactorEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, MfaFactorEntity>(MfaFactorTable)

    var user by UserEntity referencedOn MfaFactorTable.userId
    var userId by MfaFactorTable.userId
    var type by MfaFactorTable.type
    var secret by MfaFactorTable.secret
    var lastUsedStep by MfaFactorTable.lastUsedStep
    var verifiedAt by MfaFactorTable.verifiedAt
    var lastUsedAt by MfaFactorTable.lastUsedAt
    var createdAt by MfaFactorTable.createdAt
}
