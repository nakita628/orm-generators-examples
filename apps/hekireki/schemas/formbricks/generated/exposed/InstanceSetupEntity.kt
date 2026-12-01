package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * Singleton row recording that the instance's initial setup has happened (ENG-7313).
 *
 * "Fresh instance" used to be derived from `user.count() === 0`, which re-arms the unauthenticated
 * administrator sign-up whenever the last user deletes their account. Once this row exists the
 * instance is never fresh again, whatever the user count. The fixed `id` is what keeps it a
 * singleton: a second insert collides on the primary key.
 */
class InstanceSetupEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, InstanceSetupEntity>(InstanceSetupTable)

    var completedAt by InstanceSetupTable.completedAt
}
