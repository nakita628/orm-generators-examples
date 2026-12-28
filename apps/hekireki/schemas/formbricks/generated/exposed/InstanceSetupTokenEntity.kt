package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * Singleton row holding the generated setup token of an instance that has not been set up yet (ENG-7531).
 *
 * The first replica to boot inserts it and the others read it, so all of them print and accept the same
 * token. Encrypted with `ENCRYPTION_KEY`. Deleted in the transaction that writes {@link InstanceSetup};
 * it can't be a column there, because the existence of that row means setup is done. Unused when the
 * operator sets `SETUP_TOKEN`.
 */
class InstanceSetupTokenEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, InstanceSetupTokenEntity>(InstanceSetupTokenTable)

    var encryptedToken by InstanceSetupTokenTable.encryptedToken
    var createdAt by InstanceSetupTokenTable.createdAt
}
