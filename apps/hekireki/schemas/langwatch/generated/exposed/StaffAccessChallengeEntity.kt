package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** A single-use WebAuthn challenge staff access issued to one person, for one purpose. */
class StaffAccessChallengeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, StaffAccessChallengeEntity>(StaffAccessChallengeTable)

    var userId by StaffAccessChallengeTable.userId
    var purpose by StaffAccessChallengeTable.purpose
    var challenge by StaffAccessChallengeTable.challenge
    var expiresAt by StaffAccessChallengeTable.expiresAt
    var usedAt by StaffAccessChallengeTable.usedAt
    var createdAt by StaffAccessChallengeTable.createdAt
}
