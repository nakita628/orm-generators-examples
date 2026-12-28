package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * A second factor a user signs in with. Kept off the User row because UserService caches whole
 * users in Redis, and secrets must not be copied there. One row per factor: at most one
 * authenticator app, and any number of passkeys.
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
    var credentialId by MfaFactorTable.credentialId
    var publicKey by MfaFactorTable.publicKey
    var counter by MfaFactorTable.counter
    var transports by MfaFactorTable.transports
    var name by MfaFactorTable.name
    var verifiedAt by MfaFactorTable.verifiedAt
    var lastUsedAt by MfaFactorTable.lastUsedAt
    var createdAt by MfaFactorTable.createdAt
}
