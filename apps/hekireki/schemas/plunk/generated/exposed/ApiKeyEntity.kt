package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
 * never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
 */
class ApiKeyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ApiKeyEntity>(ApiKeyTable)

    var projectId by ApiKeyTable.projectId
    var project by ProjectEntity referencedOn ApiKeyTable.projectId
    var name by ApiKeyTable.name
    var hash by ApiKeyTable.hash
    var lastFour by ApiKeyTable.lastFour
    var format by ApiKeyTable.format

    /**
     * fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
     * resource -> "read" | "write"; a missing resource means no access.
     */
    var fullAccess by ApiKeyTable.fullAccess
    var permissions by ApiKeyTable.permissions

    /** A separate flag so deleting the last allowed domain blocks the key instead of opening it up */
    var domainRestricted by ApiKeyTable.domainRestricted
    val domains by ApiKeyDomainEntity referrersOn ApiKeyDomainTable.apiKeyId
    var expiresAt by ApiKeyTable.expiresAt
    var expiryWarnedAt by ApiKeyTable.expiryWarnedAt
    var createdAt by ApiKeyTable.createdAt
    var createdById by ApiKeyTable.createdById
    var createdBy by UserEntity optionalReferencedOn ApiKeyTable.createdById
    var createdByEmail by ApiKeyTable.createdByEmail
    var lastUsedAt by ApiKeyTable.lastUsedAt
    var revokedAt by ApiKeyTable.revokedAt
    var revokedById by ApiKeyTable.revokedById
    var revokedBy by UserEntity optionalReferencedOn ApiKeyTable.revokedById
    var revokedByEmail by ApiKeyTable.revokedByEmail
    var revokeReason by ApiKeyTable.revokeReason

    /** Set on the old key when it is rolled */
    var replacedById by ApiKeyTable.replacedById
    var replacedBy by ApiKeyEntity optionalReferencedOn ApiKeyTable.replacedById
    val replaces by ApiKeyEntity optionalBackReferencedOn ApiKeyTable.replacedById
    var updatedAt by ApiKeyTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ApiKeyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
