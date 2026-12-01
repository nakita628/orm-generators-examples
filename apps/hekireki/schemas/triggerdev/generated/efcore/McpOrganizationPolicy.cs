#nullable enable

using System;

namespace Trigger.Models;

/// <summary>
/// Per-organization switches for remote MCP access. No row means everything is allowed.
/// </summary>
public partial class McpOrganizationPolicy
{
    public string Id { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public bool AllowMcp { get; set; } = true;

    public bool AllowConnections { get; set; } = true;

    public bool AllowPersonalTokens { get; set; } = true;

    public virtual User? UpdatedBy { get; set; }

    public string? UpdatedById { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
