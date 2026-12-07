package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable

/** A workspace a brand kit with `workspaces` availability is available in. */
object BrandKitWorkspaceTable : CompositeIdTable("\"BrandKitWorkspace\"") {
    val brandKitId =
        reference(
            "brandKitId",
            BrandKitTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"BrandKitWorkspace_brandKitId_fkey\"",
        )
    val workspaceId =
        reference(
            "workspaceId",
            WorkspaceTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"BrandKitWorkspace_workspaceId_fkey\"",
        )
    override val primaryKey = PrimaryKey(brandKitId, workspaceId, name = "\"BrandKitWorkspace_pkey\"")

    init {
        addIdColumn(brandKitId)
        addIdColumn(workspaceId)
        index("\"BrandKitWorkspace_workspaceId_idx\"", false, workspaceId)
    }
}
