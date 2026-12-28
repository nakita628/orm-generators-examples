package superproductivity.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * Sign-up link the owner of a server without SMTP creates; see
 * src/private-install/private-install.store.ts. Redeeming deletes the row.
 */
object InviteTable : IdTable<String>("invites") {
    override val id = text("id").entityId()
    val tokenHash = text("token_hash").uniqueIndex("invites_token_hash_key")
    val createdBy =
        reference(
            "created_by",
            UserTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "invites_created_by_fkey",
        )
    val createdAt = long("created_at")
    val expiresAt = long("expires_at")
    override val primaryKey = PrimaryKey(id, name = "invites_pkey")

    init {
        index("invites_created_by_idx", false, createdBy)
    }
}
