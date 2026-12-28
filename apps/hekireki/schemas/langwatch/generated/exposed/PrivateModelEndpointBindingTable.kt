package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A hostname an organization bound to one of its own private endpoints (ADR-203). The endpoint
 * is a plain column: the owning service removes the bindings with the endpoint.
 */
object PrivateModelEndpointBindingTable : IdTable<String>("\"PrivateModelEndpointBinding\"") {
    override val id = text("id").entityId()
    val organizationId = text("organizationId")
    val endpointId = text("endpointId")
    val hostname = text("hostname")
    val createdById = text("createdById").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"PrivateModelEndpointBinding_pkey\"")

    init {
        index("\"PrivateModelEndpointBinding_endpointId_idx\"", false, endpointId)
        uniqueIndex("\"PrivateModelEndpointBinding_organizationId_hostname_key\"", organizationId, hostname)
    }
}
