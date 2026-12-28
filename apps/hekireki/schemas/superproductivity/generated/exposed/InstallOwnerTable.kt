package superproductivity.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * The owner of a server without SMTP: at most one row (the CHECK on
 * `singleton` lives in the migration). Set at owner setup or by
 * scripts/set-owner.ts; deleting the owner's account empties it.
 */
object InstallOwnerTable : IdTable<Boolean>("install_owner") {
    override val id = bool("singleton").default(true).entityId()
    val userId =
        reference(
            "user_id",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "install_owner_user_id_fkey",
        ).uniqueIndex("install_owner_user_id_key")
    override val primaryKey = PrimaryKey(id, name = "install_owner_pkey")
}
