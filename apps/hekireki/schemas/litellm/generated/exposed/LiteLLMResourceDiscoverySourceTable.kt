package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.core.java.javaUUID
import java.util.UUID

object LiteLLMResourceDiscoverySourceTable : IdTable<UUID>("\"LiteLLM_ResourceDiscoverySource\"") {
    override val id = javaUUID("source_id").entityId()
    val name = text("name")
    val credentialName = text("credential_name")
    val scope = text("scope")
    val provider = text("provider")
    val resourceType = text("resource_type")
    val account = text("account").nullable()
    val project = text("project").nullable()
    val region = text("region").nullable()
    val projectNumber = text("project_number").nullable()
    val revision = long("revision").default(1L)
    val inventoryRevision = long("inventory_revision").default(0L)
    val intervalSeconds = integer("interval_seconds")
    val crashes = integer("crashes").default(0)
    val failures = integer("failures").default(0)
    val state = text("state").default("active")
    val due = pgTimestamptz("due", 6)
    val retryAfter = pgTimestamptz("retry_after", 6).nullable()
    val scanId = javaUUID("scan_id").nullable()
    val expires = pgTimestamptz("expires", 6).nullable()
    val attempted = pgTimestamptz("attempted", 6).nullable()
    val successfulFinish = pgTimestamptz("successful_finish", 6).nullable()
    val result = text("result").nullable()
    val error = text("error").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"LiteLLM_ResourceDiscoverySource_pkey\"")
}
