package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A brand kit (GLOSSARY "Brand kit", ADR-0067): an organization-level look that surveys use. Every
 * survey stores its kit; a workspace stores its Workspace default kit; an organization may store an
 * Organization default kit.
 */
class BrandKitEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, BrandKitEntity>(BrandKitTable)

    var createdAt by BrandKitTable.createdAt
    var updatedAt by BrandKitTable.updatedAt
    var name by BrandKitTable.name
    var organizationId by BrandKitTable.organizationId
    var organization by OrganizationEntity referencedOn BrandKitTable.organizationId

    /**
     * [Styling] The theme, in the workspace styling shape. `allowStyleOverwrite` is the kit's
     * "Allow survey-level styling" lock: false locks the kit, which then ignores Survey-level styling.
     */
    var styling by BrandKitTable.styling

    /** [Logo] The kit's logo. null = none. */
    var logo by BrandKitTable.logo

    /** [CustomCssStored] The kit's custom CSS, light and dark, written only by the shared save service. */
    var customCss by BrandKitTable.customCss

    /** [CustomCssStored] The one recoverable previous CSS revision, source included. */
    var customCssPrevious by BrandKitTable.customCssPrevious

    /** Favicon URL for link surveys (ENG-7667). The upgrade copies the organization's whitelabel favicon. */
    var faviconUrl by BrandKitTable.faviconUrl

    /** Link preview (Open Graph) image URL (ENG-7667). A survey's own preview image wins over it. */
    var linkPreviewImageUrl by BrandKitTable.linkPreviewImageUrl

    /** Where link surveys show the logo (ENG-7668). Upgraded kits keep today's position, top left. */
    var logoPlacement by BrandKitTable.logoPlacement

    /**
     * The kit's email style (ADR 0099), as `ZBrandKitEmailStyle` in apps/web: only the fields an owner set
     * (logo, six colors, footer HTML). null or an absent field = follow the kit's survey style.
     */
    var email by BrandKitTable.email

    /** All workspaces, or only the workspaces in `workspaces` (the `McpGrant` pattern). */
    var availability by BrandKitTable.availability
    val workspaces by BrandKitWorkspaceEntity referrersOn BrandKitWorkspaceTable.brandKitId
    val surveys by SurveyEntity referrersOn SurveyTable.brandKitId
    val creatives by CreativeEntity optionalReferrersOn CreativeTable.brandKitId
    val defaultForWorkspaces by WorkspaceEntity referrersOn WorkspaceTable.defaultBrandKitId
    val defaultForOrganization by OrganizationEntity optionalBackReferencedOn OrganizationTable.defaultBrandKitId
    val retainedFiles by BrandKitRetainedFileEntity referrersOn BrandKitRetainedFileTable.brandKitId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(BrandKitTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
