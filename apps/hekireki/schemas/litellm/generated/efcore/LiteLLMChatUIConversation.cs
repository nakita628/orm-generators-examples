#nullable enable

using System;
using System.Collections.Generic;

namespace LiteLLM.Models;

public partial class LiteLLMChatUIConversation
{
    public string Id { get; set; } = null!;

    public string Owner { get; set; } = null!;

    public string Title { get; set; } = null!;

    public string? DefaultModel { get; set; }

    public string? A2aAgentId { get; set; }

    public bool Pinned { get; set; } = false;

    public bool Archived { get; set; } = false;

    public int Revision { get; set; } = 0;

    public string? A2aContextId { get; set; }

    public string? A2aTaskId { get; set; }

    public string? Active { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ICollection<LiteLLMChatUIMessage> Messages { get; set; } = new List<LiteLLMChatUIMessage>();
}
