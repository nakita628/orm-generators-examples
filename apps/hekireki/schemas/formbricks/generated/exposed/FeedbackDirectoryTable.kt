package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Represents a feedback directory (Hub tenant) owned by an organization.
 * Directories group feedback data and are assigned to workspaces for access control.
 *
 * @property id - Unique identifier for the directory
 * @property name - Display name of the directory
 * @property isArchived - Soft delete flag
 * @property organization - The parent organization
 * @property workspaces - Workspaces assigned to this directory
 */
object FeedbackDirectoryTable : IdTable<String>("\"FeedbackDirectory\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val name = text("name")
    val isArchived = bool("isArchived").default(false)
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"FeedbackDirectory_organizationId_fkey\"",
        )

    /** Retained when the dataset loses its last workspace; defaults only on creation. */
    val knowledgeGraphId = text("knowledgeGraphId").databaseGenerated()

    /** How the Dashboard Viewer access conditions combine: every one ("all") or at least one ("any"). */
    val viewerAccessJoin =
        pgEnum("viewerAccessJoin", "\"DashboardViewerAccessJoin\"", DashboardViewerAccessJoin.entries, DashboardViewerAccessJoin::dbName)
            .default(DashboardViewerAccessJoin.ALL)
    override val primaryKey = PrimaryKey(id, name = "\"FeedbackDirectory_pkey\"")

    init {
        index("\"FeedbackDirectory_knowledgeGraphId_organizationId_idx\"", false, knowledgeGraphId, organizationId)
        uniqueIndex("\"FeedbackDirectory_organizationId_name_key\"", organizationId, name)
        foreignKey(
            knowledgeGraphId to KnowledgeGraphTable.id,
            organizationId to KnowledgeGraphTable.organizationId,
            onDelete = ReferenceOption.NO_ACTION,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"FeedbackDirectory_knowledgeGraphId_organizationId_fkey\"",
        )
    }
}
