#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One prepaid credits purchase (ADR-250): a one-off Stripe Checkout payment, spent first on
/// billable Strict PII checks for 12 months. Billing owns it. Amounts are whole US cents.
/// </summary>
public partial class CreditPurchase
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    /// <summary>
    /// The credit bought, in US cents, whatever currency the card was charged in.
    /// </summary>
    public int AmountUsdCents { get; set; }

    /// <summary>
    /// What the card was charged before VAT, in the minor unit of `chargedCurrency` (the same number in EUR as in USD).
    /// </summary>
    public int ChargedAmountMinor { get; set; }

    /// <summary>
    /// "USD" or "EUR".
    /// </summary>
    public string ChargedCurrency { get; set; } = null!;

    /// <summary>
    /// One purchase per paid checkout: a replayed webhook finds this row.
    /// </summary>
    public string StripeCheckoutSessionId { get; set; } = null!;

    public string? StripePaymentIntentId { get; set; }

    public string? StripeInvoiceId { get; set; }

    public string? PurchasedByUserId { get; set; }

    /// <summary>
    /// When our webhook recorded the paid checkout, never Stripe's event time.
    /// </summary>
    public DateTime PurchasedAt { get; set; }

    /// <summary>
    /// purchasedAt plus 12 calendar months.
    /// </summary>
    public DateTime ExpiresAt { get; set; }

    /// <summary>
    /// "paid", "disputed", "kept" (a dispute we won) or "refunded_by_stripe".
    /// </summary>
    public string State { get; set; } = "paid";

    public DateTime? DisputedAt { get; set; }

    public DateTime? KeptAt { get; set; }

    public DateTime? RefundedAt { get; set; }

    /// <summary>
    /// When "Your credits ran out" went out for this, the newest purchase.
    /// </summary>
    public DateTime? DepletionNoticeSentAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
