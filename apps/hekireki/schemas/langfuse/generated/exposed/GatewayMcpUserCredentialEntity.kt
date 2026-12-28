package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class GatewayMcpUserCredentialEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GatewayMcpUserCredentialEntity>(GatewayMcpUserCredentialTable)

    var organizationId by GatewayMcpUserCredentialTable.organizationId
    var organization by OrganizationEntity referencedOn GatewayMcpUserCredentialTable.organizationId
    var serverId by GatewayMcpUserCredentialTable.serverId
    var server by GatewayMcpServerEntity referencedOn GatewayMcpUserCredentialTable.serverId
    var userId by GatewayMcpUserCredentialTable.userId
    var user by UserEntity referencedOn GatewayMcpUserCredentialTable.userId
    var encryptedCredential by GatewayMcpUserCredentialTable.encryptedCredential
    var displaySecretKey by GatewayMcpUserCredentialTable.displaySecretKey
    var expiresAt by GatewayMcpUserCredentialTable.expiresAt
    var createdAt by GatewayMcpUserCredentialTable.createdAt
    var updatedAt by GatewayMcpUserCredentialTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(GatewayMcpUserCredentialTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
