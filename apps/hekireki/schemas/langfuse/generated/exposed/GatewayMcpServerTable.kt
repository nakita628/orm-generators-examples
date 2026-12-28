package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

object GatewayMcpServerTable : IdTable<String>("gateway_mcp_servers") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId =
        reference(
            "organization_id",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_mcp_servers_organization_id_fkey",
        )
    val type =
        pgEnum("type", "\"GatewayMcpServerType\"", GatewayMcpServerType.entries, GatewayMcpServerType::dbName).default(
            GatewayMcpServerType.REMOTE,
        )
    val name = text("name")
    val url = text("url").nullable()
    val authType =
        pgEnum("auth_type", "\"GatewayMcpAuthType\"", GatewayMcpAuthType.entries, GatewayMcpAuthType::dbName).default(
            GatewayMcpAuthType.NONE,
        )
    val authHeaderName = text("auth_header_name").nullable()
    val authHeaderPrefix = text("auth_header_prefix").nullable()
    val oauthConfig = jsonb<String>("oauth_config", { it }, { it }).nullable()
    val encryptedCredential = text("encrypted_credential").nullable()
    val disabledCapabilities =
        array(
            "disabled_capabilities",
            PgEnumColumnType("\"GatewayMcpCapability\"", GatewayMcpCapability.entries, GatewayMcpCapability::dbName),
        ).nullable().databaseDefault("'{}'") { emptyList() }
    val instructions = text("instructions").nullable()
    val virtualSources = jsonb<String>("virtual_sources", { it }, { it }).nullable()
    val createdBy =
        optReference(
            "created_by",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_mcp_servers_created_by_fkey",
        )
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "gateway_mcp_servers_pkey")

    init {
        index("gateway_mcp_servers_org_created_at_id_idx", false, organizationId, createdAt, id)
        uniqueIndex("gateway_mcp_servers_organization_id_name_key", organizationId, name)
    }
}
