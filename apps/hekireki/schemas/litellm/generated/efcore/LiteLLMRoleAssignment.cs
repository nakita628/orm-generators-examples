#nullable enable

using System;

namespace LiteLLM.Models;

public partial class LiteLLMRoleAssignment
{
    public string UserId { get; set; } = null!;

    public string RoleId { get; set; } = null!;

    public string AssignedBy { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual LiteLLMUserTable User { get; set; } = null!;
}
