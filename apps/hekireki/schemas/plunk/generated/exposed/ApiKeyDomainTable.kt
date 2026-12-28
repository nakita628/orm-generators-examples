package plunk.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable

object ApiKeyDomainTable : CompositeIdTable("api_key_domains") {
    val apiKeyId =
        reference(
            "apiKeyId",
            ApiKeyTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"api_key_domains_apiKeyId_fkey\"",
        )
    val domainId =
        reference(
            "domainId",
            DomainTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"api_key_domains_domainId_fkey\"",
        )
    override val primaryKey = PrimaryKey(apiKeyId, domainId, name = "api_key_domains_pkey")

    init {
        addIdColumn(apiKeyId)
        addIdColumn(domainId)
        index("\"api_key_domains_domainId_idx\"", false, domainId)
    }
}
