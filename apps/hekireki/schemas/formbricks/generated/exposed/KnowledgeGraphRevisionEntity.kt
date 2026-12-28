package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeID
import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.CompositeEntity
import org.jetbrains.exposed.v1.dao.CompositeEntityClass

/** Immutable context versions, including the initial empty graph. Written in the graph transaction. */
class KnowledgeGraphRevisionEntity(
    id: EntityID<CompositeID>,
) : CompositeEntity(id) {
    companion object : CompositeEntityClass<KnowledgeGraphRevisionEntity>(KnowledgeGraphRevisionTable)

    val graphId by KnowledgeGraphRevisionTable.graphId
    val graph by KnowledgeGraphEntity referencedOn KnowledgeGraphRevisionTable.graphId
    val revision by KnowledgeGraphRevisionTable.revision
    var createdAt by KnowledgeGraphRevisionTable.createdAt
    var document by KnowledgeGraphRevisionTable.document
}
