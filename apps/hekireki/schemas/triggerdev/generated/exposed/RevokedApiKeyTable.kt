package triggerdev.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Records of previously-valid API keys that are still accepted for authentication
 * during a grace window after rotation. Extend or end the grace period by updating `expiresAt`.
 */
object RevokedApiKeyTable : IdTable<String>("\"RevokedApiKey\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val apiKey = text("apiKey")
    val runtimeEnvironmentId =
        reference(
            "runtimeEnvironmentId",
            RuntimeEnvironmentTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"RevokedApiKey_runtimeEnvironmentId_fkey\"",
        )
    val expiresAt = pgTimestamp("expiresAt", 3)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }

    /**
     * Set when the rotated key is known to be compromised. Until `expiresAt` it can only
     * trigger tasks, instead of keeping full access for the grace period.
     */
    val quarantinedAt = pgTimestamp("quarantinedAt", 3).nullable()

    /**
     * When a quarantined key was last used, so its owner can tell whether anything still uses it.
     * Written at most once a minute, and only while the key is quarantined.
     */
    val lastUsedAt = pgTimestamp("lastUsedAt", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "\"RevokedApiKey_pkey\"")

    init {
        index("\"RevokedApiKey_apiKey_idx\"", false, apiKey)
        index("\"RevokedApiKey_runtimeEnvironmentId_idx\"", false, runtimeEnvironmentId)
    }
}
