#nullable enable

using System;
using System.Collections.Generic;

namespace InboxZero.Models;

public partial class SnoozedThread
{
    public string Id { get; set; } = null!;

    public DateTime UpdatedAt { get; set; }

    public string ThreadId { get; set; } = null!;

    public DateTime ScheduledFor { get; set; }

    public SnoozedThreadStatus Status { get; set; } = SnoozedThreadStatus.Pending;

    public string? ClientMutationId { get; set; }

    public string? ClientMutationPayloadHash { get; set; }

    public bool ArchiveStarted { get; set; } = false;

    public DateTime? ArchiveClaimedAt { get; set; }

    public string? PendingArchiveMessageId { get; set; }

    public DateTime? PendingArchiveDispatchedAt { get; set; }

    public string? ArchiveFolderId { get; set; }

    public string? InboxFolderId { get; set; }

    public List<string>? RestoreMessageIds { get; set; } = new List<string>();

    public string? TargetOutcomes { get; set; }

    public List<string>? PendingRollbackMessageIds { get; set; } = new List<string>();

    public DateTime? RollbackDispatchedAt { get; set; }

    public List<string>? RollbackArchiveObservedIds { get; set; } = new List<string>();

    public string EmailAccountId { get; set; } = null!;

    public virtual EmailAccount EmailAccount { get; set; } = null!;
}
