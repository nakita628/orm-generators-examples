#nullable enable

using System;

namespace AnythingLLM.Models;

public partial class Roles
{
    public int Id { get; set; }

    public string Name { get; set; } = null!;

    public string Label { get; set; } = null!;

    public string Permissions { get; set; } = "[]";

    public DateTime CreatedAt { get; set; }

    public DateTime LastUpdatedAt { get; set; }
}
