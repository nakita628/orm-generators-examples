#nullable enable

using System;

namespace Trigger.Models;

/// <summary>
/// An OAuth client blocked from an organization's MCP access, for one member or for everyone.
/// scopeKey is the userId for CONNECTION and "*" for ORGANIZATION_CLIENT (a CHECK enforces it).
/// </summary>
public partial class McpClientBlock
{
    public string Id { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public McpClientBlockScope Scope { get; set; }

    public virtual User? User { get; set; }

    public string? UserId { get; set; }

    public virtual OAuthClient OauthClient { get; set; } = null!;

    public string OauthClientId { get; set; } = null!;

    public string ScopeKey { get; set; } = null!;

    public virtual User? BlockedBy { get; set; }

    public string? BlockedById { get; set; }

    public DateTime CreatedAt { get; set; }
}
