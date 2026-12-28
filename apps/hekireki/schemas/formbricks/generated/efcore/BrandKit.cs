#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// A brand kit (GLOSSARY "Brand kit", ADR-0067): an organization-level look that surveys use. Every
/// survey stores its kit; a workspace stores its Workspace default kit; an organization may store an
/// Organization default kit.
/// </summary>
public partial class BrandKit
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    /// <summary>
    /// [Styling] The theme, in the workspace styling shape. `allowStyleOverwrite` is the kit's
    /// "Allow survey-level styling" lock: false locks the kit, which then ignores Survey-level styling.
    /// </summary>
    public string Styling { get; set; } = "{\"allowStyleOverwrite\":true}";

    /// <summary>
    /// [Logo] The kit's logo. null = none.
    /// </summary>
    public string? Logo { get; set; }

    /// <summary>
    /// [CustomCssStored] The kit's custom CSS, light and dark, written only by the shared save service.
    /// </summary>
    public string? CustomCss { get; set; }

    /// <summary>
    /// [CustomCssStored] The one recoverable previous CSS revision, source included.
    /// </summary>
    public string? CustomCssPrevious { get; set; }

    /// <summary>
    /// Favicon URL for link surveys (ENG-7667). The upgrade copies the organization's whitelabel favicon.
    /// </summary>
    public string? FaviconUrl { get; set; }

    /// <summary>
    /// Link preview (Open Graph) image URL (ENG-7667). A survey's own preview image wins over it.
    /// </summary>
    public string? LinkPreviewImageUrl { get; set; }

    /// <summary>
    /// Where link surveys show the logo (ENG-7668). Upgraded kits keep today's position, top left.
    /// </summary>
    public BrandKitLogoPlacement LogoPlacement { get; set; } = BrandKitLogoPlacement.TopLeft;

    /// <summary>
    /// The kit's email style (ADR 0099), as `ZBrandKitEmailStyle` in apps/web: only the fields an owner set
    /// (logo, six colors, footer HTML). null or an absent field = follow the kit's survey style.
    /// </summary>
    public string? Email { get; set; }

    /// <summary>
    /// All workspaces, or only the workspaces in `workspaces` (the `McpGrant` pattern).
    /// </summary>
    public BrandKitAvailability Availability { get; set; } = BrandKitAvailability.All;

    public virtual ICollection<BrandKitWorkspace> Workspaces { get; set; } = new List<BrandKitWorkspace>();

    public virtual ICollection<Survey> Surveys { get; set; } = new List<Survey>();

    public virtual ICollection<Creative> Creatives { get; set; } = new List<Creative>();

    public virtual ICollection<Workspace> DefaultForWorkspaces { get; set; } = new List<Workspace>();

    public virtual Organization? DefaultForOrganization { get; set; }

    public virtual ICollection<BrandKitRetainedFile> RetainedFiles { get; set; } = new List<BrandKitRetainedFile>();
}
