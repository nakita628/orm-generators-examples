package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class LiteLLMResourceDiscoveryInventoryEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<LiteLLMResourceDiscoveryInventoryEntity>(LiteLLMResourceDiscoveryInventoryTable)

    val sourceId by LiteLLMResourceDiscoveryInventoryTable.sourceId
    val source by LiteLLMResourceDiscoverySourceEntity referencedOn LiteLLMResourceDiscoveryInventoryTable.sourceId
    val resourceType by LiteLLMResourceDiscoveryInventoryTable.resourceType
    val externalId by LiteLLMResourceDiscoveryInventoryTable.externalId
    var name by LiteLLMResourceDiscoveryInventoryTable.name
    var version by LiteLLMResourceDiscoveryInventoryTable.version
    var firstSeen by LiteLLMResourceDiscoveryInventoryTable.firstSeen
    var lastSeen by LiteLLMResourceDiscoveryInventoryTable.lastSeen
    var missingSince by LiteLLMResourceDiscoveryInventoryTable.missingSince
}
