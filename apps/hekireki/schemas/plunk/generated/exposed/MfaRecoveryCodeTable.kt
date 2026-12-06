package plunk.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

/**
 * Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
 * TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
 * and lets a submitted code be found with one indexed lookup.
 */
object MfaRecoveryCodeTable : IdTable<String>("mfa_recovery_codes") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val userId =
        reference(
            "userId",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"mfa_recovery_codes_userId_fkey\"",
        )
    val codeHash = text("codeHash").uniqueIndex("\"mfa_recovery_codes_codeHash_key\"")
    val usedAt = pgTimestamp("usedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "mfa_recovery_codes_pkey")

    init {
        index("\"mfa_recovery_codes_userId_idx\"", false, userId)
    }
}
