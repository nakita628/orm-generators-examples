#nullable enable

using System;

namespace Typebot.Models;

public partial class PendingWorkspaceCleanup
{
    public string WorkspaceId { get; set; } = null!;

    public string? RequestedById { get; set; }

    public string? ClaimableCustomPlanId { get; set; }

    public DateTime CheckoutExpiresAt { get; set; }

    public string StripeIds { get; set; } = null!;

    public string? StripeIdToRecheck { get; set; }

    public DateTime? StripeRecheckAt { get; set; }

    public bool HasFilesToDelete { get; set; }

    public string? WorkflowId { get; set; }

    public DateTime? ClaimedUntil { get; set; }
}
