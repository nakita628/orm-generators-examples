package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An operator's enrolled coding agent (ADR-202, staff-access module). Its key `lwsr_<lookupId>_<secret>`
 * can only create, poll, redeem and end its own staff access requests; the secret is stored as its SHA-256 hash.
 */
object StaffAccessRequesterTable : IdTable<String>("\"StaffAccessRequester\"") {
    override val id = text("id").entityId()
    val ownerUserId = text("ownerUserId")
    val name = text("name")
    val lookupId = text("lookupId").uniqueIndex("\"StaffAccessRequester_lookupId_key\"")
    val hashedSecret = text("hashedSecret")
    val expiresAt = pgTimestamp("expiresAt", 3)
    val revokedAt = pgTimestamp("revokedAt", 3).nullable()
    val lastUsedAt = pgTimestamp("lastUsedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"StaffAccessRequester_pkey\"")

    init {
        index("\"StaffAccessRequester_ownerUserId_idx\"", false, ownerUserId)
    }
}
