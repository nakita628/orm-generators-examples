package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A private endpoint staff registered for one organization (ADR-203): the exact addresses of a
 * PrivateLink endpoint's interfaces and the one port it serves. Owned by model-provider.
 */
object PrivateModelEndpointTable : IdTable<String>("\"PrivateModelEndpoint\"") {
    override val id = text("id").entityId()
    val organizationId = text("organizationId")
    val name = text("name")
    val region = text("region")
    val addresses = array("addresses", TextColumnType()).nullable()
    val port = integer("port")
    val createdById = text("createdById").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"PrivateModelEndpoint_pkey\"")

    init {
        index("\"PrivateModelEndpoint_organizationId_idx\"", false, organizationId)
    }
}
