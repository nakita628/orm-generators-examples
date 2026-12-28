package typebot.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class PendingFileDeletionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, PendingFileDeletionEntity>(PendingFileDeletionTable)

    var workspaceId by PendingFileDeletionTable.workspaceId
    var typebotId by PendingFileDeletionTable.typebotId
    var resultIds by PendingFileDeletionTable.resultIds
    var deleteBot by PendingFileDeletionTable.deleteBot
    var exportVersion by PendingFileDeletionTable.exportVersion
    var stores by PendingFileDeletionTable.stores
    var recheck by PendingFileDeletionTable.recheck
    var nextAttemptAt by PendingFileDeletionTable.nextAttemptAt
}
