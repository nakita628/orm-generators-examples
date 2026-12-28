#nullable enable

using System;

namespace LiteLLM.Models;

public partial class LiteLLMDestructiveMigration
{
    public string MigrationName { get; set; } = null!;

    public DateTime AppliedAt { get; set; }
}
