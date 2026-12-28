#nullable enable

using System;

namespace Langfuse.Models;

public partial class GatewayVirtualModel
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string Slug { get; set; } = null!;

    public string Steps { get; set; } = "[]";

    public string? CreatedBy { get; set; }

    public virtual User? CreatedByUser { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
