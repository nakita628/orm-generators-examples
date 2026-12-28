#nullable enable

using System;

namespace LiteLLM.Models;

public partial class LiteLLMResourceDiscoveryInventory
{
    public Guid SourceId { get; set; }

    public virtual LiteLLMResourceDiscoverySource Source { get; set; } = null!;

    public string ResourceType { get; set; } = null!;

    public string ExternalId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string? Version { get; set; }

    public DateTime FirstSeen { get; set; }

    public DateTime LastSeen { get; set; }

    public DateTime? MissingSince { get; set; }
}
