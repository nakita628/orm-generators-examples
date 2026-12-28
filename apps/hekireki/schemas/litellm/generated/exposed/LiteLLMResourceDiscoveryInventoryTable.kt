package litellm.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable

object LiteLLMResourceDiscoveryInventoryTable : CompositeIdTable("\"LiteLLM_ResourceDiscoveryInventory\"") {
    val sourceId =
        reference(
            "source_id",
            LiteLLMResourceDiscoverySourceTable,
            onDelete = ReferenceOption.RESTRICT,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"LiteLLM_ResourceDiscoveryInventory_source_id_fkey\"",
        )
    val resourceType = text("resource_type").entityId()
    val externalId = text("external_id").entityId()
    val name = text("name")
    val version = text("version").nullable()
    val firstSeen = pgTimestamptz("first_seen", 6)
    val lastSeen = pgTimestamptz("last_seen", 6)
    val missingSince = pgTimestamptz("missing_since", 6).nullable()
    override val primaryKey = PrimaryKey(sourceId, resourceType, externalId, name = "discovery_inventory_pk")

    init {
        addIdColumn(sourceId)
        index("discovery_missing", false, sourceId, resourceType, missingSince)
    }
}
