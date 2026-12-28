package plunk.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable

object McpConnectionProjectTable : CompositeIdTable("mcp_connection_projects") {
    val connectionId =
        reference(
            "connectionId",
            McpConnectionTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"mcp_connection_projects_connectionId_fkey\"",
        )
    val projectId =
        reference(
            "projectId",
            ProjectTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"mcp_connection_projects_projectId_fkey\"",
        )
    override val primaryKey = PrimaryKey(connectionId, projectId, name = "mcp_connection_projects_pkey")

    init {
        addIdColumn(connectionId)
        addIdColumn(projectId)
        index("\"mcp_connection_projects_projectId_idx\"", false, projectId)
    }
}
