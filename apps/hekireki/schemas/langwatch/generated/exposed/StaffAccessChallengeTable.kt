package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** A single-use WebAuthn challenge staff access issued to one person, for one purpose. */
object StaffAccessChallengeTable : IdTable<String>("\"StaffAccessChallenge\"") {
    override val id = text("id").entityId()
    val userId = text("userId")
    val purpose = text("purpose")
    val challenge = text("challenge")
    val expiresAt = pgTimestamp("expiresAt", 3)
    val usedAt = pgTimestamp("usedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"StaffAccessChallenge_pkey\"")

    init {
        index("\"StaffAccessChallenge_userId_purpose_idx\"", false, userId, purpose)
    }
}
