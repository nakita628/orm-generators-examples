#nullable enable

using System;
using System.Collections.Generic;

namespace Langfuse.Models;

public partial class GatewayPolicy
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public GatewayPolicyType Type { get; set; }

    public string Name { get; set; } = null!;

    public string Config { get; set; } = "{}";

    public string? CreatedBy { get; set; }

    public virtual User? CreatedByUser { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ICollection<GatewayPolicyAssignment> Assignments { get; set; } = new List<GatewayPolicyAssignment>();
}
