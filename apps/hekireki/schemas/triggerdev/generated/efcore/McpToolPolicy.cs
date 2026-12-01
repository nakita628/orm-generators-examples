#nullable enable

using System;

namespace Trigger.Models;

/// <summary>
/// Per-organization choice of whether a remote MCP write tool asks for confirmation. No row means ASK.
/// </summary>
public partial class McpToolPolicy
{
    public string Id { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string ToolName { get; set; } = null!;

    public McpConfirmationMode Mode { get; set; }

    public virtual User? UpdatedBy { get; set; }

    public string? UpdatedById { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
