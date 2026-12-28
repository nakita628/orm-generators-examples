#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// Represents the top-level organizational hierarchy in Formbricks.
/// Self-hosting instances typically have a single organization, while Formbricks Cloud
/// supports multiple organizations with multi-tenancy.
///
/// @property id - Unique identifier for the organization
/// @property name - Display name of the organization
/// @property memberships - User memberships within the organization
/// @property workspaces - Collection of workspaces owned by the organization
/// @property billing - JSON field containing billing information
/// @property whitelabel - Whitelabel configuration for the organization
/// @property isAISmartToolsEnabled - Controls access to AI smart tools (e.g. translations) that never touch collected data
/// @property displayTimeZone - Optional IANA time zone used for human-facing response timestamps (exports, integrations) and for the calendar days behind the analytics date filters (survey summary, charts, dashboards); null means UTC
/// </summary>
public partial class Organization
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string Name { get; set; } = null!;

    public virtual ICollection<Membership> Memberships { get; set; } = new List<Membership>();

    public virtual ICollection<Workspace> Workspaces { get; set; } = new List<Workspace>();

    public virtual OrganizationBilling? Billing { get; set; }

    public virtual ICollection<OrganizationSetupCheckout> SetupCheckouts { get; set; } = new List<OrganizationSetupCheckout>();

    /// <summary>
    /// [OrganizationWhitelabel]
    /// </summary>
    public string Whitelabel { get; set; } = "{}";

    public virtual ICollection<Invite> Invites { get; set; } = new List<Invite>();

    public bool IsAISmartToolsEnabled { get; set; } = false;

    public string? DisplayTimeZone { get; set; }

    /// <summary>
    /// Whether link and in-app surveys show the "Powered by Formbricks" badge. Hiding it needs the
    /// remove-branding licence. Replaces the workspace columns of the same name, kept for one release.
    /// </summary>
    public bool LinkSurveyBranding { get; set; } = true;

    public bool InAppSurveyBranding { get; set; } = true;

    /// <summary>
    /// Respondent email branding; hiding it requires the remove-branding licence (ADR 0098).
    /// </summary>
    public bool EmailBranding { get; set; } = true;

    public virtual ICollection<Team> Teams { get; set; } = new List<Team>();

    public virtual ICollection<ApiKey> ApiKeys { get; set; } = new List<ApiKey>();

    public virtual ICollection<FeedbackDirectory> FeedbackDirectories { get; set; } = new List<FeedbackDirectory>();

    public virtual ICollection<KnowledgeGraph> KnowledgeGraphs { get; set; } = new List<KnowledgeGraph>();

    public virtual ICollection<ContactDirectory> ContactDirectories { get; set; } = new List<ContactDirectory>();

    public virtual ICollection<RetentionPolicy> RetentionPolicies { get; set; } = new List<RetentionPolicy>();

    public virtual ICollection<RetentionExemption> RetentionExemptions { get; set; } = new List<RetentionExemption>();

    public virtual ICollection<RetentionRun> RetentionRuns { get; set; } = new List<RetentionRun>();

    public virtual ICollection<RetentionNotice> RetentionNotices { get; set; } = new List<RetentionNotice>();

    public virtual ICollection<McpGrantOrganization> McpGrants { get; set; } = new List<McpGrantOrganization>();

    public virtual ICollection<MemberAttributeKey> MemberAttributeKeys { get; set; } = new List<MemberAttributeKey>();

    public virtual ICollection<BrandKit> BrandKits { get; set; } = new List<BrandKit>();

    /// <summary>
    /// The Organization default kit (GLOSSARY): new workspaces start with it. null = none, and a new
    /// workspace then gets a fresh kit.
    /// </summary>
    public virtual BrandKit? DefaultBrandKit { get; set; }

    public string? DefaultBrandKitId { get; set; }
}
