#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// An organisation's agreement to auto top-up of prepaid credits (ADR-253), kept for good: a new
/// agreement ends the one before as replaced, and no row is deleted (Visa stored credentials).
/// </summary>
public partial class CreditAutoTopUpAgreement
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    /// <summary>
    /// "on", "paused" (a top-up waits for the cardholder) or "ended".
    /// </summary>
    public string Status { get; set; } = "on";

    /// <summary>
    /// The credit each top-up adds, in US cents: the purchase's amount.
    /// </summary>
    public int AmountUsdCents { get; set; }

    /// <summary>
    /// What each top-up charges before tax, in the minor unit of `chargedCurrency`.
    /// </summary>
    public int ChargedAmountMinor { get; set; }

    public string ChargedCurrency { get; set; } = null!;

    public int ThresholdUsdCents { get; set; }

    public int MonthlyLimitUsdCents { get; set; }

    public string StripeCustomerId { get; set; } = null!;

    /// <summary>
    /// The card saved at the checkout that turned it on.
    /// </summary>
    public string StripePaymentMethodId { get; set; } = null!;

    public string CardBrand { get; set; } = null!;

    public string CardLast4 { get; set; } = null!;

    public string TermsVersion { get; set; } = null!;

    /// <summary>
    /// The exact wording shown beside the box and above Pay.
    /// </summary>
    public string TermsText { get; set; } = null!;

    public string? AgreedByUserId { get; set; }

    public DateTime AgreedAt { get; set; }

    /// <summary>
    /// The paid checkout that turned it on: a replayed webhook finds this row.
    /// </summary>
    public string StripeCheckoutSessionId { get; set; } = null!;

    /// <summary>
    /// The one top-up charging now, claimed by a conditional write.
    /// </summary>
    public string? InFlightAttemptId { get; set; }

    public DateTime? PausedAt { get; set; }

    /// <summary>
    /// The pause's "confirm this payment" email is still to be sent; the sweep sends it again.
    /// </summary>
    public bool ConfirmMailPending { get; set; } = false;

    /// <summary>
    /// The UTC month ("2026-12") the "monthly limit reached" email went out for.
    /// </summary>
    public string? LimitNoticeMonth { get; set; }

    public DateTime? EndedAt { get; set; }

    /// <summary>
    /// "turned_off", "declined", "not_confirmed", "not_chargeable", "disputed", "refunded" or "replaced".
    /// </summary>
    public string? EndReason { get; set; }

    public string? EndedByUserId { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
