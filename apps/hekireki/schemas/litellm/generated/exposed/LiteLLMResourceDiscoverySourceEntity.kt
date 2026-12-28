package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass
import java.util.UUID

class LiteLLMResourceDiscoverySourceEntity(
    id: EntityID<UUID>,
) : Entity<UUID>(id) {
    companion object : EntityClass<UUID, LiteLLMResourceDiscoverySourceEntity>(LiteLLMResourceDiscoverySourceTable)

    var name by LiteLLMResourceDiscoverySourceTable.name
    var credentialName by LiteLLMResourceDiscoverySourceTable.credentialName
    var scope by LiteLLMResourceDiscoverySourceTable.scope
    var provider by LiteLLMResourceDiscoverySourceTable.provider
    var resourceType by LiteLLMResourceDiscoverySourceTable.resourceType
    var account by LiteLLMResourceDiscoverySourceTable.account
    var project by LiteLLMResourceDiscoverySourceTable.project
    var region by LiteLLMResourceDiscoverySourceTable.region
    var projectNumber by LiteLLMResourceDiscoverySourceTable.projectNumber
    var revision by LiteLLMResourceDiscoverySourceTable.revision
    var inventoryRevision by LiteLLMResourceDiscoverySourceTable.inventoryRevision
    var intervalSeconds by LiteLLMResourceDiscoverySourceTable.intervalSeconds
    var crashes by LiteLLMResourceDiscoverySourceTable.crashes
    var failures by LiteLLMResourceDiscoverySourceTable.failures
    var state by LiteLLMResourceDiscoverySourceTable.state
    var due by LiteLLMResourceDiscoverySourceTable.due
    var retryAfter by LiteLLMResourceDiscoverySourceTable.retryAfter
    var scanId by LiteLLMResourceDiscoverySourceTable.scanId
    var expires by LiteLLMResourceDiscoverySourceTable.expires
    var attempted by LiteLLMResourceDiscoverySourceTable.attempted
    var successfulFinish by LiteLLMResourceDiscoverySourceTable.successfulFinish
    var result by LiteLLMResourceDiscoverySourceTable.result
    var error by LiteLLMResourceDiscoverySourceTable.error
    val inventory by LiteLLMResourceDiscoveryInventoryEntity referrersOn LiteLLMResourceDiscoveryInventoryTable.sourceId
}
