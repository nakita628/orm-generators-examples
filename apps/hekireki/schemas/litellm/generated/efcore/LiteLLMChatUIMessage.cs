#nullable enable

using System;

namespace LiteLLM.Models;

public partial class LiteLLMChatUIMessage
{
    public string ConversationId { get; set; } = null!;

    public int Seq { get; set; }

    public string Id { get; set; } = null!;

    public string Role { get; set; } = null!;

    public string Parts { get; set; } = null!;

    public string? Model { get; set; }

    public string? A2aAgentId { get; set; }

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual LiteLLMChatUIConversation Conversation { get; set; } = null!;
}
