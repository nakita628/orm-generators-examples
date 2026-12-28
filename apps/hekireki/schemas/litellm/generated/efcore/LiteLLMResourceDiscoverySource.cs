#nullable enable

using System;
using System.Collections.Generic;

namespace LiteLLM.Models;

public partial class LiteLLMResourceDiscoverySource
{
    public Guid SourceId { get; set; }

    public string Name { get; set; } = null!;

    public string CredentialName { get; set; } = null!;

    public string Scope { get; set; } = null!;

    public string Provider { get; set; } = null!;

    public string ResourceType { get; set; } = null!;

    public string? Account { get; set; }

    public string? Project { get; set; }

    public string? Region { get; set; }

    public string? ProjectNumber { get; set; }

    public long Revision { get; set; } = 1L;

    public long InventoryRevision { get; set; } = 0L;

    public int IntervalSeconds { get; set; }

    public int Crashes { get; set; } = 0;

    public int Failures { get; set; } = 0;

    public string State { get; set; } = "active";

    public DateTime Due { get; set; }

    public DateTime? RetryAfter { get; set; }

    public Guid? ScanId { get; set; }

    public DateTime? Expires { get; set; }

    public DateTime? Attempted { get; set; }

    public DateTime? SuccessfulFinish { get; set; }

    public string? Result { get; set; }

    public string? Error { get; set; }

    public virtual ICollection<LiteLLMResourceDiscoveryInventory> Inventory { get; set; } = new List<LiteLLMResourceDiscoveryInventory>();
}
