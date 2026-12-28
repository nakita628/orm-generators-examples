package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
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
class WorkspaceEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, WorkspaceEntity>(WorkspaceTable)

    var createdAt by WorkspaceTable.createdAt
    var updatedAt by WorkspaceTable.updatedAt
    var name by WorkspaceTable.name
    var legacyEnvironmentId by WorkspaceTable.legacyEnvironmentId
    var organization by OrganizationEntity referencedOn WorkspaceTable.organizationId
    var organizationId by WorkspaceTable.organizationId

    /** The insert trigger supplies the organization's default for old and new writers. */
    var knowledgeGraphId by WorkspaceTable.knowledgeGraphId

    /** [WorkspaceConfig] */
    var config by WorkspaceTable.config
    var recontactDays by WorkspaceTable.recontactDays
    var placement by WorkspaceTable.placement
    var clickOutsideClose by WorkspaceTable.clickOutsideClose
    var overlay by WorkspaceTable.overlay

    /** Custom overlay colour (hex, no alpha) and opacity (10-100%). null = the preset for `overlay`. */
    var overlayColor by WorkspaceTable.overlayColor
    var overlayOpacity by WorkspaceTable.overlayOpacity
    val languages by LanguageEntity referrersOn LanguageTable.workspaceId
    val embeddedData by EmbeddedDataEntity referrersOn EmbeddedDataTable.workspaceId
    val workspaceTeams by WorkspaceTeamEntity referrersOn WorkspaceTeamTable.workspaceId
    var appSetupCompleted by WorkspaceTable.appSetupCompleted
    var customHeadScripts by WorkspaceTable.customHeadScripts
    val feedbackDirectoryWorkspaces by FeedbackDirectoryWorkspaceEntity referrersOn FeedbackDirectoryWorkspaceTable.workspaceId
    val charts by ChartEntity referrersOn ChartTable.workspaceId
    val dashboards by DashboardEntity referrersOn DashboardTable.workspaceId
    val embeddedFieldLabels by EmbeddedFieldLabelEntity referrersOn EmbeddedFieldLabelTable.workspaceId
    val creatives by CreativeEntity referrersOn CreativeTable.workspaceId
    val distributions by DistributionEntity referrersOn DistributionTable.workspaceId
    val attachmentExports by AttachmentExportEntity referrersOn AttachmentExportTable.workspaceId
    var contactDirectory by ContactDirectoryEntity optionalReferencedOn WorkspaceTable.contactDirectoryId
    var contactDirectoryId by WorkspaceTable.contactDirectoryId

    /**
     * The Workspace default kit (GLOSSARY): new surveys start with it. Required. An insert that leaves it out
     * gets the Organization default kit, or a fresh kit named after the workspace, from the
     * `brand_kit_workspace_default` trigger, so the default is DB-generated here.
     */
    var defaultBrandKit by BrandKitEntity referencedOn WorkspaceTable.defaultBrandKitId
    var defaultBrandKitId by WorkspaceTable.defaultBrandKitId
    val brandKits by BrandKitWorkspaceEntity referrersOn BrandKitWorkspaceTable.workspaceId
    val surveys by SurveyEntity referrersOn SurveyTable.workspaceId
    val contacts by ContactEntity optionalReferrersOn ContactTable.workspaceId
    val actionClasses by ActionClassEntity referrersOn ActionClassTable.workspaceId
    val contactAttributeKeys by ContactAttributeKeyEntity optionalReferrersOn ContactAttributeKeyTable.workspaceId
    val webhooks by WebhookEntity referrersOn WebhookTable.workspaceId
    val tags by TagEntity referrersOn TagTable.workspaceId
    val segments by SegmentEntity optionalReferrersOn SegmentTable.workspaceId
    val integrations by IntegrationEntity referrersOn IntegrationTable.workspaceId
    val apiKeyWorkspaces by ApiKeyWorkspaceEntity referrersOn ApiKeyWorkspaceTable.workspaceId
    val feedbackSources by FeedbackSourceEntity referrersOn FeedbackSourceTable.workspaceId
    val workflows by WorkflowEntity referrersOn WorkflowTable.workspaceId
    val surveyInvites by SurveyInviteEntity referrersOn SurveyInviteTable.workspaceId
    val workflowRuns by WorkflowRunEntity referrersOn WorkflowRunTable.workspaceId
    val workflowSchedules by WorkflowScheduleEntity referrersOn WorkflowScheduleTable.workspaceId
    val mcpGrants by McpGrantWorkspaceEntity referrersOn McpGrantWorkspaceTable.workspaceId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(WorkspaceTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
