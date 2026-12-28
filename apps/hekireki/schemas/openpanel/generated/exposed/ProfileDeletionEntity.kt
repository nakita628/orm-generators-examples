package openpanel.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

class ProfileDeletionEntity(
    id: EntityID<UUID>,
) : Entity<UUID>(id) {
    companion object : EntityClass<UUID, ProfileDeletionEntity>(ProfileDeletionTable)

    var project by ProjectEntity referencedOn ProfileDeletionTable.projectId
    var projectId by ProfileDeletionTable.projectId
    var profileId by ProfileDeletionTable.profileId
    var status by ProfileDeletionTable.status
    var requestedAt by ProfileDeletionTable.requestedAt
    var sessionIds by ProfileDeletionTable.sessionIds
    var attempts by ProfileDeletionTable.attempts
    var nextAttemptAt by ProfileDeletionTable.nextAttemptAt
    var hiddenAt by ProfileDeletionTable.hiddenAt
    var completedAt by ProfileDeletionTable.completedAt
    var createdAt by ProfileDeletionTable.createdAt
    var updatedAt by ProfileDeletionTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ProfileDeletionTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
