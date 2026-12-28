package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class ApiKeyDomainEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<ApiKeyDomainEntity>(ApiKeyDomainTable)

    val apiKeyId by ApiKeyDomainTable.apiKeyId
    val apiKey by ApiKeyEntity referencedOn ApiKeyDomainTable.apiKeyId
    val domainId by ApiKeyDomainTable.domainId
    val domain by DomainEntity referencedOn ApiKeyDomainTable.domainId
}
