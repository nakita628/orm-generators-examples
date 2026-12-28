#nullable enable

using System;

namespace Langfuse.Models;

public partial class HaloAutomationRun
{
    public string Id { get; set; } = null!;

    public string AutomationId { get; set; } = null!;

    public virtual HaloAutomation Automation { get; set; } = null!;

    public string? OccurrenceKey { get; set; }

    public DateTime? ScheduledAt { get; set; }

    public string? ManuallyTriggeredByUserId { get; set; }

    public virtual User? ManuallyTriggeredByUser { get; set; }

    public string Instruction { get; set; } = null!;

    public string Status { get; set; } = null!;

    public string? Reason { get; set; }

    public DateTime CreatedAt { get; set; }

    public string? AgentRunId { get; set; }

    public string? AgentRunProjectId { get; set; }

    public virtual InAppAgentRun? AgentRun { get; set; }
}
