package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

class McpConnectionProjectEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<McpConnectionProjectEntity>(McpConnectionProjectTable)

    val connectionId by McpConnectionProjectTable.connectionId
    val connection by McpConnectionEntity referencedOn McpConnectionProjectTable.connectionId
    val projectId by McpConnectionProjectTable.projectId
    val project by ProjectEntity referencedOn McpConnectionProjectTable.projectId
}
