#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One Stripe dispute on a credits purchase's payment (ADR-250 decision 18): each stamped once,
/// at our clock. The purchase pays for nothing while any of its disputes is open.
/// </summary>
public partial class CreditPurchaseDispute
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string CreditPurchaseId { get; set; } = null!;

    public string StripePaymentIntentId { get; set; } = null!;

    /// <summary>
    /// Stripe's dispute id (dp_...).
    /// </summary>
    public string StripeDisputeId { get; set; } = null!;

    /// <summary>
    /// When we recorded the chargeback, or the win when its opening was never seen.
    /// </summary>
    public DateTime DisputedAt { get; set; }

    /// <summary>
    /// When we recorded the win; null while the dispute stops the credit.
    /// </summary>
    public DateTime? KeptAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
