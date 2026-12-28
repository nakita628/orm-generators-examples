package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Represents the top-level organizational hierarchy in Formbricks.
 * Self-hosting instances typically have a single organization, while Formbricks Cloud
 * supports multiple organizations with multi-tenancy.
 *
 * @property id - Unique identifier for the organization
 * @property name - Display name of the organization
 * @property memberships - User memberships within the organization
 * @property workspaces - Collection of workspaces owned by the organization
 * @property billing - JSON field containing billing information
 * @property whitelabel - Whitelabel configuration for the organization
 * @property isAISmartToolsEnabled - Controls access to AI smart tools (e.g. translations) that never touch collected data
 * @property displayTimeZone - Optional IANA time zone used for human-facing response timestamps (exports, integrations) and for the calendar days behind the analytics date filters (survey summary, charts, dashboards); null means UTC
 */
class OrganizationEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, OrganizationEntity>(OrganizationTable)

    var createdAt by OrganizationTable.createdAt
    var updatedAt by OrganizationTable.updatedAt
    var name by OrganizationTable.name
    val memberships by MembershipEntity referrersOn MembershipTable.organizationId
    val workspaces by WorkspaceEntity referrersOn WorkspaceTable.organizationId
    val billing by OrganizationBillingEntity optionalBackReferencedOn OrganizationBillingTable.id
    val setupCheckouts by OrganizationSetupCheckoutEntity referrersOn OrganizationSetupCheckoutTable.organizationId

    /** [OrganizationWhitelabel] */
    var whitelabel by OrganizationTable.whitelabel
    val invites by InviteEntity referrersOn InviteTable.organizationId
    var isAISmartToolsEnabled by OrganizationTable.isAISmartToolsEnabled
    var displayTimeZone by OrganizationTable.displayTimeZone

    /**
     * Whether link and in-app surveys show the "Powered by Formbricks" badge. Hiding it needs the
     * remove-branding licence. Replaces the workspace columns of the same name, kept for one release.
     */
    var linkSurveyBranding by OrganizationTable.linkSurveyBranding
    var inAppSurveyBranding by OrganizationTable.inAppSurveyBranding

    /** Respondent email branding; hiding it requires the remove-branding licence (ADR 0098). */
    var emailBranding by OrganizationTable.emailBranding
    val teams by TeamEntity referrersOn TeamTable.organizationId
    val apiKeys by ApiKeyEntity referrersOn ApiKeyTable.organizationId
    val feedbackDirectories by FeedbackDirectoryEntity referrersOn FeedbackDirectoryTable.organizationId
    val knowledgeGraphs by KnowledgeGraphEntity referrersOn KnowledgeGraphTable.organizationId
    val contactDirectories by ContactDirectoryEntity referrersOn ContactDirectoryTable.organizationId
    val retentionPolicies by RetentionPolicyEntity referrersOn RetentionPolicyTable.organizationId
    val retentionExemptions by RetentionExemptionEntity referrersOn RetentionExemptionTable.organizationId
    val retentionRuns by RetentionRunEntity referrersOn RetentionRunTable.organizationId
    val retentionNotices by RetentionNoticeEntity referrersOn RetentionNoticeTable.organizationId
    val mcpGrants by McpGrantOrganizationEntity referrersOn McpGrantOrganizationTable.organizationId
    val memberAttributeKeys by MemberAttributeKeyEntity referrersOn MemberAttributeKeyTable.organizationId
    val brandKits by BrandKitEntity referrersOn BrandKitTable.organizationId

    /**
     * The Organization default kit (GLOSSARY): new workspaces start with it. null = none, and a new
     * workspace then gets a fresh kit.
     */
    var defaultBrandKit by BrandKitEntity optionalReferencedOn OrganizationTable.defaultBrandKitId
    var defaultBrandKitId by OrganizationTable.defaultBrandKitId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(OrganizationTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
