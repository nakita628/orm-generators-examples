package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class ApiKeyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ApiKeyEntity>(ApiKeyTable)

    var name by ApiKeyTable.name
    var keyHash by ApiKeyTable.keyHash
    var lastFour by ApiKeyTable.lastFour

    /** Optional one-line note the creator adds to say what the key is for. */
    var description by ApiKeyTable.description
    var runtimeEnvironment by RuntimeEnvironmentEntity referencedOn ApiKeyTable.runtimeEnvironmentId
    var runtimeEnvironmentId by ApiKeyTable.runtimeEnvironmentId
    var createdBy by UserEntity optionalReferencedOn ApiKeyTable.createdByUserId
    var createdByUserId by ApiKeyTable.createdByUserId
    var issuedBy by ApiKeyTable.issuedBy
    var presetId by ApiKeyTable.presetId
    var scopes by ApiKeyTable.scopes

    /** CIDR ranges this key may be used from. Empty means any IP. */
    var allowedIpRanges by ApiKeyTable.allowedIpRanges
    var lastUsedAt by ApiKeyTable.lastUsedAt
    var lastUsedIp by ApiKeyTable.lastUsedIp
    var revokedAt by ApiKeyTable.revokedAt
    var expiresAt by ApiKeyTable.expiresAt

    /**
     * Set when the key is known to be compromised. A quarantined key can only trigger
     * tasks, and stops working entirely at `quarantineExpiresAt`.
     */
    var quarantinedAt by ApiKeyTable.quarantinedAt
    var quarantineExpiresAt by ApiKeyTable.quarantineExpiresAt
    var updatedAt by ApiKeyTable.updatedAt
    var createdAt by ApiKeyTable.createdAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ApiKeyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
