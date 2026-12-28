package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
 * `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
 */
object OauthRecordTable : IdTable<String>("oauth_records") {
    override val id = text("id").entityId()
    val model = text("model")
    val payload = jsonb<String>("payload", { it }, { it })
    val grantId = text("grantId").nullable()
    val expiresAt = pgTimestamp("expiresAt", 3).nullable()
    val consumedAt = pgTimestamp("consumedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "oauth_records_pkey")

    init {
        index("\"oauth_records_grantId_idx\"", false, grantId)
        index("\"oauth_records_expiresAt_idx\"", false, expiresAt)
    }
}
