package typebot.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb

object PendingWorkspaceCleanupTable : IdTable<String>("\"PendingWorkspaceCleanup\"") {
    override val id = text("workspaceId").entityId()
    val requestedById = text("requestedById").nullable()
    val claimableCustomPlanId =
        text("claimableCustomPlanId").nullable().uniqueIndex("\"PendingWorkspaceCleanup_claimableCustomPlanId_key\"")
    val checkoutExpiresAt = pgTimestamp("checkoutExpiresAt", 3)
    val stripeIds = jsonb<String>("stripeIds", { it }, { it })
    val stripeIdToRecheck = text("stripeIdToRecheck").nullable()
    val stripeRecheckAt = pgTimestamp("stripeRecheckAt", 3).nullable()
    val hasFilesToDelete = bool("hasFilesToDelete")
    val workflowId = text("workflowId").nullable()
    val claimedUntil = pgTimestamp("claimedUntil", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "\"PendingWorkspaceCleanup_pkey\"")

    init {
        index("\"PendingWorkspaceCleanup_claimedUntil_idx\"", false, claimedUntil)
    }
}
