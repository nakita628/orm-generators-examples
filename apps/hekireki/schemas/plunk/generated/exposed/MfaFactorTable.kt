package plunk.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

/**
 * A second factor a user signs in with. Kept off the User row because UserService caches whole
 * users in Redis, and secrets must not be copied there. One row per factor, so passkeys can be
 * added later as another type with their own columns.
 */
object MfaFactorTable : IdTable<String>("mfa_factors") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val userId =
        reference(
            "userId",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"mfa_factors_userId_fkey\"",
        )
    val type = pgEnum("type", "\"MfaFactorType\"", MfaFactorType.entries, MfaFactorType::dbName)
    val secret = text("secret").nullable()
    val lastUsedStep = integer("lastUsedStep").nullable()
    val verifiedAt = pgTimestamp("verifiedAt", 3).nullable()
    val lastUsedAt = pgTimestamp("lastUsedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "mfa_factors_pkey")

    init {
        index("\"mfa_factors_userId_idx\"", false, userId)
    }
}
