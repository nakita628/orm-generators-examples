#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One "your credits payment did not go through" email per failed credits checkout (ADR-250
/// decision 14): claimed before sending, so a redelivered webhook sends nothing.
/// </summary>
public partial class CreditPaymentFailureNotice
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string StripeCheckoutSessionId { get; set; } = null!;

    /// <summary>
    /// When the email was claimed, just before it was sent.
    /// </summary>
    public DateTime ClaimedAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
