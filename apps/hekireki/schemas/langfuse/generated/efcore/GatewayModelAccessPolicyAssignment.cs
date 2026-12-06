#nullable enable

using System;

namespace Langfuse.Models;

public partial class GatewayModelAccessPolicyAssignment
{
    public string Id { get; set; } = null!;

    public string PolicyId { get; set; } = null!;

    public virtual GatewayModelAccessPolicy Policy { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public GatewayModelAccessAssignmentScope Scope { get; set; }

    public string? ApiKeyId { get; set; }

    public virtual ApiKey? ApiKey { get; set; }

    public string? UserId { get; set; }

    public virtual User? User { get; set; }

    public string? GroupId { get; set; }

    public virtual Group? Group { get; set; }

    public DateTime CreatedAt { get; set; }
}
