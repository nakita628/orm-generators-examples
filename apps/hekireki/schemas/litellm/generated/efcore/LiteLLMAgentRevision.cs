#nullable enable

using System;

namespace LiteLLM.Models;

public partial class LiteLLMAgentRevision
{
    public string Id { get; set; } = null!;

    public string ResourceType { get; set; } = "agent";

    public string ResourceId { get; set; } = null!;

    public string? TeamId { get; set; }

    public DateTime? TeamCreatedAt { get; set; }

    public string Kind { get; set; } = null!;

    public int? MadeFrom { get; set; }

    public int? Version { get; set; }

    public int? RestoredFrom { get; set; }

    public string Status { get; set; } = null!;

    public string CreatedBy { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public string? DecidedBy { get; set; }

    public DateTime? DecidedAt { get; set; }

    public string? Note { get; set; }

    public string? Config { get; set; }
}
