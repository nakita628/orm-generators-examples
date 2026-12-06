#nullable enable

using System;
using System.Collections.Generic;

namespace Langfuse.Models;

public partial class Group
{
    public string Id { get; set; } = null!;

    public string OrgId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string DisplayName { get; set; } = null!;

    public string? ExternalId { get; set; }

    public GroupSource Source { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ICollection<GroupMembership> Members { get; set; } = new List<GroupMembership>();

    public virtual ICollection<RoleAssignment> RoleAssignments { get; set; } = new List<RoleAssignment>();

    public virtual ICollection<GatewaySpendLimit> GatewaySpendLimits { get; set; } = new List<GatewaySpendLimit>();

    public virtual ICollection<GatewayGuardrailAssignment> GatewayGuardrailAssignments { get; set; } = new List<GatewayGuardrailAssignment>();

    public virtual ICollection<GatewayModelAccessPolicyAssignment> GatewayModelAccessPolicyAssignments { get; set; } = new List<GatewayModelAccessPolicyAssignment>();
}
