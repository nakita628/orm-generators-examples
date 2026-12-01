package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * An operator's enrolled coding agent (ADR-202, staff-access module). Its key `lwsr_<lookupId>_<secret>`
 * can only create, poll, redeem and end its own staff access requests; the secret is stored as its SHA-256 hash.
 */
class StaffAccessRequesterEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, StaffAccessRequesterEntity>(StaffAccessRequesterTable)

    var ownerUserId by StaffAccessRequesterTable.ownerUserId
    var name by StaffAccessRequesterTable.name
    var lookupId by StaffAccessRequesterTable.lookupId
    var hashedSecret by StaffAccessRequesterTable.hashedSecret
    var expiresAt by StaffAccessRequesterTable.expiresAt
    var revokedAt by StaffAccessRequesterTable.revokedAt
    var lastUsedAt by StaffAccessRequesterTable.lastUsedAt
    var createdAt by StaffAccessRequesterTable.createdAt
}
