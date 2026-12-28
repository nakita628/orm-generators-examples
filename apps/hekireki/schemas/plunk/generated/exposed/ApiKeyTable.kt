package plunk.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

/**
 * A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
 * never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
 */
object ApiKeyTable : IdTable<String>("api_keys") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val projectId =
        reference(
            "projectId",
            ProjectTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"api_keys_projectId_fkey\"",
        )
    val name = text("name")
    val hash = text("hash").uniqueIndex("api_keys_hash_key")
    val lastFour = text("lastFour")
    val format = pgEnum("format", "\"ApiKeyFormat\"", ApiKeyFormat.entries, ApiKeyFormat::dbName)

    /**
     * fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
     * resource -> "read" | "write"; a missing resource means no access.
     */
    val fullAccess = bool("fullAccess").default(true)
    val permissions = jsonb<String>("permissions", { it }, { it }).default("{}")

    /** A separate flag so deleting the last allowed domain blocks the key instead of opening it up */
    val domainRestricted = bool("domainRestricted").default(false)
    val expiresAt = pgTimestamp("expiresAt", 3).nullable()
    val expiryWarnedAt = pgTimestamp("expiryWarnedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val createdById =
        optReference(
            "createdById",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"api_keys_createdById_fkey\"",
        )
    val createdByEmail = text("createdByEmail").nullable()
    val lastUsedAt = pgTimestamp("lastUsedAt", 3).nullable()
    val revokedAt = pgTimestamp("revokedAt", 3).nullable()
    val revokedById =
        optReference(
            "revokedById",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"api_keys_revokedById_fkey\"",
        )
    val revokedByEmail = text("revokedByEmail").nullable()
    val revokeReason = text("revokeReason").nullable()

    /** Set on the old key when it is rolled */
    val replacedById =
        optReference(
            "replacedById",
            ApiKeyTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"api_keys_replacedById_fkey\"",
        ).uniqueIndex("\"api_keys_replacedById_key\"")
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "api_keys_pkey")

    init {
        index("\"api_keys_projectId_revokedAt_idx\"", false, projectId, revokedAt)
        index("\"api_keys_expiresAt_idx\"", false, expiresAt)
    }
}
