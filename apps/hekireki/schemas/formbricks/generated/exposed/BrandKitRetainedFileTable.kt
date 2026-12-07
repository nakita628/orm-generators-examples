package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable

/**
 * A public file a deleted workspace left in storage because a kit still showed it. The storage route
 * serves it for the kit by this key, so it never scans kits per request.
 */
object BrandKitRetainedFileTable : CompositeIdTable("\"BrandKitRetainedFile\"") {
    /** The object key as the storage route reads it: `{workspace or environment id}/public/{file name}`. */
    val storageKey = text("storageKey").entityId()
    val brandKitId =
        reference(
            "brandKitId",
            BrandKitTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"BrandKitRetainedFile_brandKitId_fkey\"",
        )
    override val primaryKey = PrimaryKey(storageKey, brandKitId, name = "\"BrandKitRetainedFile_pkey\"")

    init {
        addIdColumn(brandKitId)
        index("\"BrandKitRetainedFile_brandKitId_idx\"", false, brandKitId)
    }
}
