package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object GatewayMcpUserCredentialTable : IdTable<String>("gateway_mcp_user_credentials") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val organizationId =
        reference(
            "organization_id",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_mcp_user_credentials_organization_id_fkey",
        )
    val serverId =
        reference(
            "server_id",
            GatewayMcpServerTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_mcp_user_credentials_server_id_fkey",
        )
    val userId =
        reference(
            "user_id",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "gateway_mcp_user_credentials_user_id_fkey",
        )
    val encryptedCredential = text("encrypted_credential")
    val displaySecretKey = text("display_secret_key").nullable()
    val expiresAt = pgTimestamp("expires_at", 3).nullable()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "gateway_mcp_user_credentials_pkey")

    init {
        index("gateway_mcp_user_credentials_org_user_idx", false, organizationId, userId)
        index("gateway_mcp_user_credentials_server_idx", false, serverId)
        uniqueIndex("gateway_mcp_user_credentials_org_server_user_key", organizationId, serverId, userId)
    }
}
