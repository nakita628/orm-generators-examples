package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
 * TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
 * and lets a submitted code be found with one indexed lookup.
 */
class MfaRecoveryCodeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, MfaRecoveryCodeEntity>(MfaRecoveryCodeTable)

    var user by UserEntity referencedOn MfaRecoveryCodeTable.userId
    var userId by MfaRecoveryCodeTable.userId
    var codeHash by MfaRecoveryCodeTable.codeHash
    var usedAt by MfaRecoveryCodeTable.usedAt
    var createdAt by MfaRecoveryCodeTable.createdAt
}
