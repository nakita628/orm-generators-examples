package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A brand kit (GLOSSARY "Brand kit", ADR-0067): an organization-level look that surveys use. Every
 * survey stores its kit; a workspace stores its Workspace default kit; an organization may store an
 * Organization default kit.
 */
object BrandKitTable : IdTable<String>("\"BrandKit\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val name = text("name")
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"BrandKit_organizationId_fkey\"",
        )

    /**
     * [Styling] The theme, in the workspace styling shape. `allowStyleOverwrite` is the kit's
     * "Allow survey-level styling" lock: false locks the kit, which then ignores Survey-level styling.
     */
    val styling = jsonb<String>("styling", { it }, { it }).default("{\"allowStyleOverwrite\":true}")

    /** [Logo] The kit's logo. null = none. */
    val logo = jsonb<String>("logo", { it }, { it }).nullable()

    /** [CustomCssStored] The kit's custom CSS, light and dark, written only by the shared save service. */
    val customCss = jsonb<String>("customCss", { it }, { it }).nullable()

    /** [CustomCssStored] The one recoverable previous CSS revision, source included. */
    val customCssPrevious = jsonb<String>("customCssPrevious", { it }, { it }).nullable()

    /** Favicon URL for link surveys (ENG-7667). The upgrade copies the organization's whitelabel favicon. */
    val faviconUrl = text("faviconUrl").nullable()

    /** Link preview (Open Graph) image URL (ENG-7667). A survey's own preview image wins over it. */
    val linkPreviewImageUrl = text("linkPreviewImageUrl").nullable()

    /** Where link surveys show the logo (ENG-7668). Upgraded kits keep today's position, top left. */
    val logoPlacement =
        pgEnum("logoPlacement", "\"BrandKitLogoPlacement\"", BrandKitLogoPlacement.entries, BrandKitLogoPlacement::dbName).default(
            BrandKitLogoPlacement.TOP_LEFT,
        )

    /**
     * The kit's email style (ADR 0099), as `ZBrandKitEmailStyle` in apps/web: only the fields an owner set
     * (logo, six colors, footer HTML). null or an absent field = follow the kit's survey style.
     */
    val email = jsonb<String>("email", { it }, { it }).nullable()

    /** All workspaces, or only the workspaces in `workspaces` (the `McpGrant` pattern). */
    val availability =
        pgEnum("availability", "\"BrandKitAvailability\"", BrandKitAvailability.entries, BrandKitAvailability::dbName).default(
            BrandKitAvailability.ALL,
        )
    override val primaryKey = PrimaryKey(id, name = "\"BrandKit_pkey\"")

    init {
        uniqueIndex("\"BrandKit_organizationId_name_key\"", organizationId, name)
    }
}
