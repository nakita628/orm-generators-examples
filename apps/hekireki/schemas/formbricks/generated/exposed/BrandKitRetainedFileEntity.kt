package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/**
 * A public file a deleted workspace left in storage because a kit still showed it. The storage route
 * serves it for the kit by this key, so it never scans kits per request.
 */
class BrandKitRetainedFileEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<BrandKitRetainedFileEntity>(BrandKitRetainedFileTable)

    /** The object key as the storage route reads it: `{workspace or environment id}/public/{file name}`. */
    val storageKey by BrandKitRetainedFileTable.storageKey
    val brandKitId by BrandKitRetainedFileTable.brandKitId
    val brandKit by BrandKitEntity referencedOn BrandKitRetainedFileTable.brandKitId
}
