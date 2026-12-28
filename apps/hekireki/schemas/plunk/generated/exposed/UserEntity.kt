package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class UserEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, UserEntity>(UserTable)

    var email by UserTable.email
    var password by UserTable.password
    var type by UserTable.type
    var emailVerified by UserTable.emailVerified
    var termsAcceptedAt by UserTable.termsAcceptedAt
    var termsVersion by UserTable.termsVersion
    val memberships by MembershipEntity referrersOn MembershipTable.userId
    val mfaFactors by MfaFactorEntity referrersOn MfaFactorTable.userId
    val mfaRecoveryCodes by MfaRecoveryCodeEntity referrersOn MfaRecoveryCodeTable.userId
    val apiKeysCreated by ApiKeyEntity optionalReferrersOn ApiKeyTable.createdById
    val apiKeysRevoked by ApiKeyEntity optionalReferrersOn ApiKeyTable.revokedById
    val mcpConnections by McpConnectionEntity referrersOn McpConnectionTable.userId
    var createdAt by UserTable.createdAt
    var updatedAt by UserTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(UserTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
