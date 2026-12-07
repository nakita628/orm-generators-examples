package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/** A workspace a brand kit with `workspaces` availability is available in. */
class BrandKitWorkspaceEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<BrandKitWorkspaceEntity>(BrandKitWorkspaceTable)

    val brandKitId by BrandKitWorkspaceTable.brandKitId
    val brandKit by BrandKitEntity referencedOn BrandKitWorkspaceTable.brandKitId
    val workspaceId by BrandKitWorkspaceTable.workspaceId
    val workspace by WorkspaceEntity referencedOn BrandKitWorkspaceTable.workspaceId
}
