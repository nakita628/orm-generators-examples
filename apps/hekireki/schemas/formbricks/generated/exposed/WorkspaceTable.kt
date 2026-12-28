package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Main grouping mechanism for resources in Formbricks.
 * Each organization can have multiple workspaces to separate different applications or products.
 *
 * @property id - Unique identifier for the workspace
 * @property name - Display name of the workspace
 * @property organization - Reference to parent organization
 * @property surveys - Collection of surveys in this workspace
 * @property styling - Workspace-wide styling configuration
 * @property config - Workspace-specific configuration
 * @property recontactDays - Default recontact delay for surveys
 * @property placement - Default widget placement for in-app surveys
 */
object WorkspaceTable : IdTable<String>("\"Workspace\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val name = text("name")
    val legacyEnvironmentId = text("legacyEnvironmentId").nullable().uniqueIndex("\"Workspace_legacyEnvironmentId_key\"")
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Workspace_organizationId_fkey\"",
        )

    /** The insert trigger supplies the organization's default for old and new writers. */
    val knowledgeGraphId = text("knowledgeGraphId").databaseGenerated()

    /** [WorkspaceConfig] */
    val config = jsonb<String>("config", { it }, { it }).default("{}")
    val recontactDays = integer("recontactDays").default(7)
    val placement =
        pgEnum("placement", "\"WidgetPlacement\"", WidgetPlacement.entries, WidgetPlacement::dbName).default(WidgetPlacement.BOTTOM_RIGHT)
    val clickOutsideClose = bool("clickOutsideClose").default(true)
    val overlay = pgEnum("overlay", "\"SurveyOverlay\"", SurveyOverlay.entries, SurveyOverlay::dbName).default(SurveyOverlay.NONE)

    /** Custom overlay colour (hex, no alpha) and opacity (10-100%). null = the preset for `overlay`. */
    val overlayColor = text("overlayColor").nullable()
    val overlayOpacity = integer("overlayOpacity").nullable()
    val appSetupCompleted = bool("appSetupCompleted").default(false)
    val customHeadScripts = text("customHeadScripts").nullable()
    val contactDirectoryId =
        optReference(
            "contactDirectoryId",
            ContactDirectoryTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Workspace_contactDirectoryId_fkey\"",
        )
    val defaultBrandKitId =
        reference(
            "defaultBrandKitId",
            BrandKitTable,
            onDelete = ReferenceOption.NO_ACTION,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Workspace_defaultBrandKitId_fkey\"",
        ).databaseGenerated()
    override val primaryKey = PrimaryKey(id, name = "\"Workspace_pkey\"")

    init {
        index("\"Workspace_knowledgeGraphId_organizationId_idx\"", false, knowledgeGraphId, organizationId)
        index("\"Workspace_contactDirectoryId_idx\"", false, contactDirectoryId)
        index("\"Workspace_defaultBrandKitId_idx\"", false, defaultBrandKitId)
        uniqueIndex("\"Workspace_organizationId_name_key\"", organizationId, name)
        foreignKey(
            knowledgeGraphId to KnowledgeGraphTable.id,
            organizationId to KnowledgeGraphTable.organizationId,
            onDelete = ReferenceOption.NO_ACTION,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"Workspace_knowledgeGraphId_organizationId_fkey\"",
        )
    }
}
