#nullable enable

using System;
using System.Collections.Generic;

namespace LiteLLM.Models;

public partial class LiteLLMRole
{
    public string RoleId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string Description { get; set; } = "";

    public List<string>? Permissions { get; set; } = new List<string>();

    public int Version { get; set; } = 1;

    public DateTime CreatedAt { get; set; }

    public string CreatedBy { get; set; } = null!;

    public DateTime UpdatedAt { get; set; }

    public string UpdatedBy { get; set; } = null!;
}
