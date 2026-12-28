package superproductivity.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * The owner of a server without SMTP: at most one row (the CHECK on
 * `singleton` lives in the migration). Set at owner setup or by
 * scripts/set-owner.ts; deleting the owner's account empties it.
 */
class InstallOwnerEntity(
    id: EntityID<Boolean>,
) : Entity<Boolean>(id) {
    companion object : EntityClass<Boolean, InstallOwnerEntity>(InstallOwnerTable)

    var userId by InstallOwnerTable.userId
    var user by UserEntity referencedOn InstallOwnerTable.userId
}
