package inboxzero.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class SnoozedThreadEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, SnoozedThreadEntity>(SnoozedThreadTable)

    var updatedAt by SnoozedThreadTable.updatedAt
    var threadId by SnoozedThreadTable.threadId
    var scheduledFor by SnoozedThreadTable.scheduledFor
    var status by SnoozedThreadTable.status
    var clientMutationId by SnoozedThreadTable.clientMutationId
    var clientMutationPayloadHash by SnoozedThreadTable.clientMutationPayloadHash
    var archiveStarted by SnoozedThreadTable.archiveStarted
    var archiveClaimedAt by SnoozedThreadTable.archiveClaimedAt
    var pendingArchiveMessageId by SnoozedThreadTable.pendingArchiveMessageId
    var pendingArchiveDispatchedAt by SnoozedThreadTable.pendingArchiveDispatchedAt
    var archiveFolderId by SnoozedThreadTable.archiveFolderId
    var inboxFolderId by SnoozedThreadTable.inboxFolderId
    var restoreMessageIds by SnoozedThreadTable.restoreMessageIds
    var targetOutcomes by SnoozedThreadTable.targetOutcomes
    var pendingRollbackMessageIds by SnoozedThreadTable.pendingRollbackMessageIds
    var rollbackDispatchedAt by SnoozedThreadTable.rollbackDispatchedAt
    var rollbackArchiveObservedIds by SnoozedThreadTable.rollbackArchiveObservedIds
    var emailAccountId by SnoozedThreadTable.emailAccountId
    var emailAccount by EmailAccountEntity referencedOn SnoozedThreadTable.emailAccountId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(SnoozedThreadTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
