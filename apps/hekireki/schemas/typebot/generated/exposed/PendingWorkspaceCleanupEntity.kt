package typebot.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

class PendingWorkspaceCleanupEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, PendingWorkspaceCleanupEntity>(PendingWorkspaceCleanupTable)

    var requestedById by PendingWorkspaceCleanupTable.requestedById
    var claimableCustomPlanId by PendingWorkspaceCleanupTable.claimableCustomPlanId
    var checkoutExpiresAt by PendingWorkspaceCleanupTable.checkoutExpiresAt
    var stripeIds by PendingWorkspaceCleanupTable.stripeIds
    var stripeIdToRecheck by PendingWorkspaceCleanupTable.stripeIdToRecheck
    var stripeRecheckAt by PendingWorkspaceCleanupTable.stripeRecheckAt
    var hasFilesToDelete by PendingWorkspaceCleanupTable.hasFilesToDelete
    var workflowId by PendingWorkspaceCleanupTable.workflowId
    var claimedUntil by PendingWorkspaceCleanupTable.claimedUntil
}
