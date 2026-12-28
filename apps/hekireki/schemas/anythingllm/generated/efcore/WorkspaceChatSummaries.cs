#nullable enable

using System;

namespace AnythingLLM.Models;

public partial class WorkspaceChatSummaries
{
    public int Id { get; set; }

    public int WorkspaceId { get; set; }

    public int? ThreadId { get; set; }

    public int? UserId { get; set; }

    public string Summary { get; set; } = null!;

    public int LastChatId { get; set; }

    public int? MarkerChatId { get; set; }

    public int ChatCount { get; set; } = 0;

    public int OriginalTokens { get; set; } = 0;

    public int SummaryTokens { get; set; } = 0;

    public DateTime CreatedAt { get; set; }

    public virtual Workspaces Workspace { get; set; } = null!;

    public virtual WorkspaceThreads? Thread { get; set; }

    public virtual Users? User { get; set; }
}
