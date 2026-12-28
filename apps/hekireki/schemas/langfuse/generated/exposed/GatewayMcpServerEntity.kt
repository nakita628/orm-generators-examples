package langfuse.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class GatewayMcpServerEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, GatewayMcpServerEntity>(GatewayMcpServerTable)

    var organizationId by GatewayMcpServerTable.organizationId
    var organization by OrganizationEntity referencedOn GatewayMcpServerTable.organizationId
    var type by GatewayMcpServerTable.type
    var name by GatewayMcpServerTable.name
    var url by GatewayMcpServerTable.url
    var authType by GatewayMcpServerTable.authType
    var authHeaderName by GatewayMcpServerTable.authHeaderName
    var authHeaderPrefix by GatewayMcpServerTable.authHeaderPrefix
    var oauthConfig by GatewayMcpServerTable.oauthConfig
    var encryptedCredential by GatewayMcpServerTable.encryptedCredential
    var disabledCapabilities by GatewayMcpServerTable.disabledCapabilities
    var instructions by GatewayMcpServerTable.instructions
    var virtualSources by GatewayMcpServerTable.virtualSources
    var createdBy by GatewayMcpServerTable.createdBy
    var createdByUser by UserEntity optionalReferencedOn GatewayMcpServerTable.createdBy
    var createdAt by GatewayMcpServerTable.createdAt
    var updatedAt by GatewayMcpServerTable.updatedAt
    val userCredentials by GatewayMcpUserCredentialEntity referrersOn GatewayMcpUserCredentialTable.serverId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(GatewayMcpServerTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
