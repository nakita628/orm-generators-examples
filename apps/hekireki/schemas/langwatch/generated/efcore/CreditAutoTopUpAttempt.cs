#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One auto top-up charge (ADR-253); its id is the Stripe idempotency key of every call it makes.
/// </summary>
public partial class CreditAutoTopUpAttempt
{
    public string Id { get; set; } = null!;

    public string AgreementId { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public int AmountUsdCents { get; set; }

    public int ChargedAmountMinor { get; set; }

    public string ChargedCurrency { get; set; } = null!;

    /// <summary>
    /// "claimed" (not yet sent), "charging", "paid", "needs_confirmation", "declined" or "voided".
    /// </summary>
    public string Status { get; set; } = "charging";

    public string? StripeInvoiceId { get; set; }

    /// <summary>
    /// The invoice's page, where the cardholder confirms a payment the bank asked about.
    /// </summary>
    public string? ConfirmUrl { get; set; }

    public string? FailureCode { get; set; }

    public DateTime StartedAt { get; set; }

    public DateTime? SettledAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
