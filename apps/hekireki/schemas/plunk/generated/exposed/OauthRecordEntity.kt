package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
 * `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
 */
class OauthRecordEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, OauthRecordEntity>(OauthRecordTable)

    var model by OauthRecordTable.model
    var payload by OauthRecordTable.payload
    var grantId by OauthRecordTable.grantId
    var expiresAt by OauthRecordTable.expiresAt
    var consumedAt by OauthRecordTable.consumedAt
    var createdAt by OauthRecordTable.createdAt
}
