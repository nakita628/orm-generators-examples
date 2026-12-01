#nullable enable

using System;

namespace Postiz.Models;

public partial class AutomationRun
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string AutomationId { get; set; } = null!;

    public string IntegrationId { get; set; } = null!;

    public string Platform { get; set; } = null!;

    public string AccountId { get; set; } = null!;

    public string? PostId { get; set; }

    public string ReleaseId { get; set; } = null!;

    public string EventId { get; set; } = null!;

    public string SenderId { get; set; } = null!;

    public string? SenderName { get; set; }

    public string Text { get; set; } = null!;

    public AutomationRunStatus Status { get; set; } = AutomationRunStatus.Queued;

    public string? Reason { get; set; }

    public string? ReplyId { get; set; }

    public string? MessageId { get; set; }

    public string? RecipientId { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Automation Automation { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;
}
